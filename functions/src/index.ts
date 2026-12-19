import * as admin from "firebase-admin";
import { onCall, HttpsError } from "firebase-functions/v2/https";

admin.initializeApp();
const db = admin.firestore();

function assertStaffOrAdmin(auth: { token: Record<string, unknown> } | undefined): string {
  if (!auth) {
    throw new HttpsError("unauthenticated", "Authentication is required.");
  }
  const role = String(auth.token.role ?? "");
  if (!["admin", "manager", "staff"].includes(role)) {
    throw new HttpsError("permission-denied", "Staff or admin role is required.");
  }
  return role;
}

export const healthCheck = onCall(async () => ({
  status: "ok",
  service: "nakhla-and-co-api",
  timestamp: new Date().toISOString(),
}));

export const setUserRole = onCall(async (request) => {
  if (!request.auth || request.auth.token.role !== "admin") {
    throw new HttpsError("permission-denied", "Only admins may update user roles.");
  }

  const { targetUid, role } = request.data as { targetUid?: string; role?: string };
  const allowedRoles = ["customer", "staff", "manager", "admin"];
  if (!targetUid || !role || !allowedRoles.includes(role)) {
    throw new HttpsError("invalid-argument", "Valid targetUid and role are required.");
  }

  await admin.auth().setCustomUserClaims(targetUid, { role });
  await db.collection("users").doc(targetUid).set(
    { role, updatedAt: admin.firestore.FieldValue.serverTimestamp() },
    { merge: true }
  );

  await db.collection("auditLogs").add({
    actorUid: request.auth.uid,
    actorRole: "admin",
    action: "user.role.updated",
    resourceType: "user",
    resourceId: targetUid,
    after: { role },
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return { success: true, targetUid, role };
});

interface CheckoutItemInput {
  productId: string;
  variantId?: string;
  quantity: number;
  customBox?: {
    boxConfigId: string;
    packagingId: string;
    flavourQuantities: Record<string, number>;
    giftMessage?: string;
  };
}

/**
 * Trusted server-side order creation with idempotency, price & coupon validation,
 * and transactional inventory reservation.
 */
export const createOrder = onCall(async (request) => {
  const data = request.data as {
    idempotencyKey?: string;
    items?: CheckoutItemInput[];
    couponCode?: string;
    paymentMethod?: string;
    customer?: { name: string; email: string; phone: string; whatsapp: string };
    shippingAddress?: { city: string; area: string; address: string; postalCode?: string };
  };

  if (!data.idempotencyKey || !data.items || data.items.length === 0) {
    throw new HttpsError("invalid-argument", "Idempotency key and cart items are required.");
  }

  const existing = await db
    .collection("orders")
    .where("idempotencyKey", "==", data.idempotencyKey)
    .limit(1)
    .get();
  if (!existing.empty) {
    return { orderId: existing.docs[0].id, deduplicated: true };
  }

  const settingsSnap = await db.collection("businessSettings").doc("main").get();
  const settings = settingsSnap.data() ?? {};
  const deliveryFeeStd = Number(settings.deliveryFeeStandardPkr ?? 250);
  const freeThreshold = Number(settings.freeDeliveryThresholdPkr ?? 5000);
  const prepaidPct = Number(settings.prepaidDiscountPercent ?? 10);

  const now = new Date();
  const orderId = `NK-${now.getFullYear()}${String(now.getMonth() + 1).padStart(2, "0")}${String(
    now.getDate()
  ).padStart(2, "0")}-${Math.floor(1000 + Math.random() * 9000)}`;

  await db.runTransaction(async (tx) => {
    let subtotalPkr = 0;
    const itemSnapshots: Record<string, unknown>[] = [];

    for (const item of data.items!) {
      if (item.quantity <= 0) {
        throw new HttpsError("invalid-argument", "Item quantity must be positive.");
      }

      if (item.customBox) {
        const boxSnap = await tx.get(
          db.collection("boxConfigurations").doc(item.customBox.boxConfigId)
        );
        if (!boxSnap.exists) {
          throw new HttpsError("not-found", "Invalid box configuration.");
        }
        const box = boxSnap.data()!;
        const totalDates = Object.values(item.customBox.flavourQuantities).reduce(
          (a, b) => a + b,
          0
        );
        if (totalDates !== Number(box.capacity)) {
          throw new HttpsError("invalid-argument", "Custom box capacity mismatch.");
        }

        let datesCost = 0;
        for (const [flvId, qty] of Object.entries(item.customBox.flavourQuantities)) {
          if (qty <= 0) continue;
          const flvSnap = await tx.get(db.collection("flavours").doc(flvId));
          if (!flvSnap.exists || flvSnap.data()!.isAvailable === false) {
            throw new HttpsError("failed-precondition", `Flavour ${flvId} is unavailable.`);
          }
          datesCost += Number(flvSnap.data()!.pricePerPiecePkr) * qty;
        }
        const unitPrice =
          Number(box.basePricePkr ?? 0) + Number(box.customizationFeePkr ?? 0) + datesCost;
        subtotalPkr += unitPrice * item.quantity;
        itemSnapshots.push({
          title: `Custom ${box.name}`,
          quantity: item.quantity,
          unitPricePkr: unitPrice,
          customBox: item.customBox,
        });
      } else if (item.variantId) {
        const varRef = db.collection("productVariants").doc(item.variantId);
        const varSnap = await tx.get(varRef);
        if (!varSnap.exists) {
          throw new HttpsError("not-found", `Variant ${item.variantId} not found.`);
        }
        const v = varSnap.data()!;
        const available = Number(v.availableStock ?? 0);
        if (available < item.quantity) {
          throw new HttpsError("failed-precondition", `Insufficient stock for ${v.title}.`);
        }
        tx.update(varRef, {
          availableStock: available - item.quantity,
          reservedStock: Number(v.reservedStock ?? 0) + item.quantity,
          soldQuantity: Number(v.soldQuantity ?? 0) + item.quantity,
        });
        const unitPrice = Number(v.salePricePkr ?? v.regularPricePkr ?? 0);
        subtotalPkr += unitPrice * item.quantity;
        itemSnapshots.push({
          productId: item.productId,
          variantId: item.variantId,
          title: v.title,
          sku: v.sku,
          quantity: item.quantity,
          unitPricePkr: unitPrice,
        });
      }
    }

    let discountPkr = 0;
    if (data.couponCode) {
      const cRef = db.collection("coupons").doc(data.couponCode.toUpperCase());
      const cSnap = await tx.get(cRef);
      if (cSnap.exists && cSnap.data()!.isActive === true) {
        const c = cSnap.data()!;
        if (subtotalPkr >= Number(c.minOrderPkr ?? 0)) {
          discountPkr =
            c.type === "fixed"
              ? Math.min(Number(c.value), subtotalPkr)
              : Math.min(Math.round((subtotalPkr * Number(c.value)) / 100), Number(c.maxDiscountPkr ?? 10000));
          tx.update(cRef, { usedCount: admin.firestore.FieldValue.increment(1) });
        }
      }
    }

    const afterCoupon = Math.max(0, subtotalPkr - discountPkr);
    const prepaidDiscountPkr =
      data.paymentMethod === "bank_transfer" ? Math.round((afterCoupon * prepaidPct) / 100) : 0;
    const deliveryFeePkr = afterCoupon - prepaidDiscountPkr >= freeThreshold ? 0 : deliveryFeeStd;
    const totalPkr = Math.max(0, afterCoupon - prepaidDiscountPkr + deliveryFeePkr);

    tx.set(db.collection("orders").doc(orderId), {
      orderNumber: orderId,
      userId: request.auth?.uid ?? null,
      idempotencyKey: data.idempotencyKey,
      customer: data.customer ?? {},
      shippingAddress: data.shippingAddress ?? {},
      items: itemSnapshots,
      subtotalPkr,
      discountPkr,
      prepaidDiscountPkr,
      deliveryFeePkr,
      totalPkr,
      paymentMethod: data.paymentMethod ?? "cod",
      paymentStatus: "pending",
      orderStatus: "pending",
      statusHistory: [
        {
          status: "pending",
          note: "Order created via trusted checkout function",
          timestamp: admin.firestore.Timestamp.now(),
        },
      ],
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  });

  return { orderId, deduplicated: false };
});

export const updateOrderStatus = onCall(async (request) => {
  const role = assertStaffOrAdmin(request.auth);
  const { orderId, orderStatus, paymentStatus, courier, trackingNumber, note } = request.data as {
    orderId?: string;
    orderStatus?: string;
    paymentStatus?: string;
    courier?: string;
    trackingNumber?: string;
    note?: string;
  };
  if (!orderId) {
    throw new HttpsError("invalid-argument", "orderId is required.");
  }

  const ref = db.collection("orders").doc(orderId);
  await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists) {
      throw new HttpsError("not-found", "Order not found.");
    }
    const update: Record<string, unknown> = {
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };
    if (orderStatus) {
      update.orderStatus = orderStatus;
      update.statusHistory = admin.firestore.FieldValue.arrayUnion({
        status: orderStatus,
        note: note ?? `Updated by ${role}`,
        actorUid: request.auth!.uid,
        timestamp: admin.firestore.Timestamp.now(),
      });
    }
    if (paymentStatus) update.paymentStatus = paymentStatus;
    if (courier !== undefined) update.courier = courier;
    if (trackingNumber !== undefined) update.trackingNumber = trackingNumber;
    tx.update(ref, update);
  });

  return { success: true, orderId };
});
