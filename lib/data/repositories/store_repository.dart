import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nakhla_store/core/errors/app_exception.dart';
import 'package:nakhla_store/core/providers/firebase_providers.dart';
import 'package:nakhla_store/data/seed/seed_catalog.dart';
import 'package:nakhla_store/domain/models/box_and_bundle_models.dart';
import 'package:nakhla_store/domain/models/catalog_models.dart';
import 'package:nakhla_store/domain/models/cms_and_ops_models.dart';
import 'package:nakhla_store/domain/models/commerce_models.dart';
import 'package:nakhla_store/domain/models/product_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class StoreState {
  const StoreState({
    required this.categories,
    required this.collections,
    required this.flavours,
    required this.products,
    required this.boxConfigurations,
    required this.bundles,
    required this.coupons,
    required this.reviews,
    required this.videoTestimonials,
    required this.faqs,
    required this.orders,
    required this.corporateEnquiries,
    required this.weddingEnquiries,
    required this.expenses,
    required this.productionBatches,
    required this.settings,
    this.cartItems = const [],
    this.appliedCouponCode = '',
    this.wishlistProductIds = const {},
    this.newsletterEmails = const [],
    this.processedIdempotencyKeys = const {},
  });

  final List<CategoryModel> categories;
  final List<CollectionModel> collections;
  final List<FlavourModel> flavours;
  final List<ProductModel> products;
  final List<BoxConfigurationModel> boxConfigurations;
  final List<BundleModel> bundles;
  final List<CouponModel> coupons;
  final List<ReviewModel> reviews;
  final List<VideoTestimonialModel> videoTestimonials;
  final List<FaqModel> faqs;
  final List<OrderModel> orders;
  final List<CorporateEnquiryModel> corporateEnquiries;
  final List<WeddingEnquiryModel> weddingEnquiries;
  final List<ExpenseModel> expenses;
  final List<ProductionBatchModel> productionBatches;
  final BusinessSettingsModel settings;
  final List<CartItemModel> cartItems;
  final String appliedCouponCode;
  final Set<String> wishlistProductIds;
  final List<String> newsletterEmails;
  final Set<String> processedIdempotencyKeys;

  int get cartItemCount =>
      cartItems.fold(0, (acc, item) => acc + item.quantity);

  int get cartSubtotalPkr =>
      cartItems.fold(0, (acc, item) => acc + item.lineTotalPkr);

  bool get cartAllowsCod =>
      cartItems.every((i) => i.allowCod) &&
      cartSubtotalPkr <= settings.codMaxOrderPkr;

  CouponModel? get appliedCoupon {
    if (appliedCouponCode.isEmpty) return null;
    for (final c in coupons) {
      if (c.code.toUpperCase() == appliedCouponCode.toUpperCase()) return c;
    }
    return null;
  }

  int get cartCouponDiscountPkr =>
      appliedCoupon?.calculateDiscount(cartSubtotalPkr) ?? 0;

  int deliveryFeeFor(int subtotalAfterDiscount) {
    if (subtotalAfterDiscount <= 0) return 0;
    if (subtotalAfterDiscount >= settings.freeDeliveryThresholdPkr) return 0;
    return settings.deliveryFeeStandardPkr;
  }

  StoreState copyWith({
    List<CategoryModel>? categories,
    List<CollectionModel>? collections,
    List<FlavourModel>? flavours,
    List<ProductModel>? products,
    List<BoxConfigurationModel>? boxConfigurations,
    List<BundleModel>? bundles,
    List<CouponModel>? coupons,
    List<ReviewModel>? reviews,
    List<VideoTestimonialModel>? videoTestimonials,
    List<FaqModel>? faqs,
    List<OrderModel>? orders,
    List<CorporateEnquiryModel>? corporateEnquiries,
    List<WeddingEnquiryModel>? weddingEnquiries,
    List<ExpenseModel>? expenses,
    List<ProductionBatchModel>? productionBatches,
    BusinessSettingsModel? settings,
    List<CartItemModel>? cartItems,
    String? appliedCouponCode,
    Set<String>? wishlistProductIds,
    List<String>? newsletterEmails,
    Set<String>? processedIdempotencyKeys,
  }) {
    return StoreState(
      categories: categories ?? this.categories,
      collections: collections ?? this.collections,
      flavours: flavours ?? this.flavours,
      products: products ?? this.products,
      boxConfigurations: boxConfigurations ?? this.boxConfigurations,
      bundles: bundles ?? this.bundles,
      coupons: coupons ?? this.coupons,
      reviews: reviews ?? this.reviews,
      videoTestimonials: videoTestimonials ?? this.videoTestimonials,
      faqs: faqs ?? this.faqs,
      orders: orders ?? this.orders,
      corporateEnquiries: corporateEnquiries ?? this.corporateEnquiries,
      weddingEnquiries: weddingEnquiries ?? this.weddingEnquiries,
      expenses: expenses ?? this.expenses,
      productionBatches: productionBatches ?? this.productionBatches,
      settings: settings ?? this.settings,
      cartItems: cartItems ?? this.cartItems,
      appliedCouponCode: appliedCouponCode ?? this.appliedCouponCode,
      wishlistProductIds: wishlistProductIds ?? this.wishlistProductIds,
      newsletterEmails: newsletterEmails ?? this.newsletterEmails,
      processedIdempotencyKeys:
          processedIdempotencyKeys ?? this.processedIdempotencyKeys,
    );
  }
}

class StoreNotifier extends Notifier<StoreState> {
  static const String _cartPrefsKey = 'nakhla_cart_v1';
  static const String _wishlistPrefsKey = 'nakhla_wishlist_v1';
  final Uuid _uuid = const Uuid();

  FirebaseFirestore? get _firestore => ref.read(firestoreProvider);

  @override
  StoreState build() {
    Future.microtask(_restorePersistedState);
    return StoreState(
      categories: SeedCatalog.categories,
      collections: SeedCatalog.collections,
      flavours: SeedCatalog.flavours,
      products: SeedCatalog.products,
      boxConfigurations: SeedCatalog.boxConfigurations,
      bundles: SeedCatalog.bundles,
      coupons: SeedCatalog.coupons,
      reviews: SeedCatalog.reviews,
      videoTestimonials: SeedCatalog.videoTestimonials,
      faqs: SeedCatalog.faqs,
      orders: SeedCatalog.initialOrders,
      corporateEnquiries: SeedCatalog.initialCorporateEnquiries,
      weddingEnquiries: SeedCatalog.initialWeddingEnquiries,
      expenses: SeedCatalog.initialExpenses,
      productionBatches: SeedCatalog.initialProductionBatches,
      settings: SeedCatalog.initialSettings,
    );
  }

  Future<void> _restorePersistedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartRaw = prefs.getString(_cartPrefsKey);
      final wishlistRaw = prefs.getStringList(_wishlistPrefsKey);
      List<CartItemModel>? restoredCart;
      if (cartRaw != null && cartRaw.isNotEmpty) {
        final decoded = jsonDecode(cartRaw) as List<dynamic>;
        restoredCart = decoded
            .map((e) => CartItemModel.fromMap(e as Map<String, dynamic>))
            .toList();
      }
      if (restoredCart != null || wishlistRaw != null) {
        state = state.copyWith(
          cartItems: restoredCart ?? state.cartItems,
          wishlistProductIds: wishlistRaw != null
              ? wishlistRaw.toSet()
              : state.wishlistProductIds,
        );
      }
    } catch (_) {
      // Ignore storage read failures in restricted environments.
    }
  }

  Future<void> _persistCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        state.cartItems.map((e) => e.toMap()).toList(),
      );
      await prefs.setString(_cartPrefsKey, encoded);
    } catch (_) {}
  }

  Future<void> _persistWishlist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _wishlistPrefsKey,
        state.wishlistProductIds.toList(),
      );
    } catch (_) {}
  }

  // ---- WISHLIST & NEWSLETTER ----

  void toggleWishlist(String productId) {
    final next = Set<String>.from(state.wishlistProductIds);
    if (!next.add(productId)) {
      next.remove(productId);
    }
    state = state.copyWith(wishlistProductIds: next);
    _persistWishlist();
  }

  void subscribeNewsletter(String email) {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || state.newsletterEmails.contains(normalized)) {
      return;
    }
    state = state.copyWith(
      newsletterEmails: [...state.newsletterEmails, normalized],
    );
    _firestore?.collection('newsletterSubscribers').doc(normalized).set({
      'email': normalized,
      'subscribedAt': FieldValue.serverTimestamp(),
    });
  }

  // ---- CART OPERATIONS ----

  void addProductToCart(
    ProductModel product, {
    ProductVariantModel? variant,
    int quantity = 1,
  }) {
    final selectedVariant =
        variant ??
        (product.variants.isNotEmpty ? product.variants.first : null);
    final key = '${product.id}_${selectedVariant?.id ?? 'default'}';
    final existingIdx = state.cartItems.indexWhere((i) => i.id == key);

    final next = List<CartItemModel>.from(state.cartItems);
    if (existingIdx >= 0) {
      final current = next[existingIdx];
      next[existingIdx] = current.copyWith(
        quantity: current.quantity + quantity,
      );
    } else {
      next.add(
        CartItemModel(
          id: key,
          productId: product.id,
          title: product.title,
          sku: selectedVariant?.sku ?? product.sku,
          variantId: selectedVariant?.id ?? '',
          variantTitle: selectedVariant?.title ?? product.packSubtitle,
          unitPricePkr:
              selectedVariant?.effectivePricePkr ?? product.effectivePricePkr,
          regularPricePkr:
              selectedVariant?.regularPricePkr ?? product.regularPricePkr,
          costPricePkr: selectedVariant?.costPricePkr ?? product.costPricePkr,
          quantity: quantity,
          accentHex: product.accentHex,
          imageUrl: product.images.isNotEmpty ? product.images.first : '',
          allowCod: product.allowCod,
        ),
      );
    }
    state = state.copyWith(cartItems: next);
    _persistCart();
  }

  void addBundleToCart(BundleModel bundle) {
    final key = 'bundle_${bundle.id}';
    final existingIdx = state.cartItems.indexWhere((i) => i.id == key);
    final next = List<CartItemModel>.from(state.cartItems);
    if (existingIdx >= 0) {
      next[existingIdx] = next[existingIdx].copyWith(
        quantity: next[existingIdx].quantity + 1,
      );
    } else {
      next.add(
        CartItemModel(
          id: key,
          productId: bundle.id,
          title: bundle.title,
          sku: 'NK-BND-${bundle.id.toUpperCase()}',
          variantTitle: bundle.includedItemsSummary.join(' + '),
          unitPricePkr: bundle.bundlePricePkr,
          regularPricePkr: bundle.regularTotalPkr,
          costPricePkr: (bundle.bundlePricePkr * 0.45).round(),
          quantity: 1,
          accentHex: bundle.accentHex,
          allowCod: true,
        ),
      );
    }
    state = state.copyWith(cartItems: next);
    _persistCart();
  }

  void addCustomBoxToCart(
    CustomBoxSelection selection, {
    String? replaceItemId,
  }) {
    final item = CartItemModel(
      id: replaceItemId ?? 'custom_${_uuid.v4()}',
      productId: 'custom_box_${selection.boxConfigId}',
      title: 'Custom ${selection.boxName}',
      sku: 'NK-CUSTOM-${selection.capacity}',
      variantTitle: selection.summaryLine,
      unitPricePkr: selection.unitPricePkr,
      regularPricePkr: selection.unitPricePkr,
      costPricePkr: (selection.unitPricePkr * 0.44).round(),
      quantity: 1,
      accentHex: 0xFF6E1F2A,
      allowCod: false,
      customBox: selection,
    );

    final next = List<CartItemModel>.from(state.cartItems);
    final idx = next.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      next[idx] = item;
    } else {
      next.add(item);
    }
    state = state.copyWith(cartItems: next);
    _persistCart();
  }

  void updateCartQuantity(String itemId, int quantity) {
    if (quantity <= 0) {
      removeCartItem(itemId);
      return;
    }
    final next = state.cartItems
        .map((e) => e.id == itemId ? e.copyWith(quantity: quantity) : e)
        .toList();
    state = state.copyWith(cartItems: next);
    _persistCart();
  }

  void removeCartItem(String itemId) {
    state = state.copyWith(
      cartItems: state.cartItems.where((e) => e.id != itemId).toList(),
    );
    _persistCart();
  }

  void clearCart() {
    state = state.copyWith(cartItems: const [], appliedCouponCode: '');
    _persistCart();
  }

  String? applyCoupon(String rawCode) {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) return 'Enter a coupon code.';
    final match = state.coupons.where((c) => c.code.toUpperCase() == code);
    if (match.isEmpty) return 'Coupon "$code" is not valid.';
    final coupon = match.first;
    if (!coupon.isActive) return 'Coupon "$code" is inactive.';
    if (coupon.usedCount >= coupon.usageLimit) {
      return 'Coupon "$code" has reached its usage limit.';
    }
    if (state.cartSubtotalPkr < coupon.minOrderPkr) {
      return 'Minimum order of Rs. ${coupon.minOrderPkr} required for $code.';
    }
    state = state.copyWith(appliedCouponCode: coupon.code);
    return null;
  }

  void removeCoupon() {
    state = state.copyWith(appliedCouponCode: '');
  }

  // ---- CHECKOUT & ORDER CREATION (IDEMPOTENT + INVENTORY VALIDATED) ----

  OrderModel placeOrder({
    required String idempotencyKey,
    required String customerName,
    required String email,
    required String phone,
    required String whatsapp,
    required String city,
    required String area,
    required String address,
    required PaymentMethod paymentMethod,
    String? userId,
    String postalCode = '',
    String deliveryInstructions = '',
    String receiptFileName = '',
  }) {
    if (state.processedIdempotencyKeys.contains(idempotencyKey)) {
      throw const ValidationException(
        'This checkout request has already been processed.',
      );
    }
    if (state.cartItems.isEmpty) {
      throw const ValidationException('Your cart is empty.');
    }
    if (paymentMethod == PaymentMethod.cod && !state.cartAllowsCod) {
      throw const ValidationException(
        'Cash on Delivery is unavailable for custom boxes or orders exceeding the COD limit.',
      );
    }

    // Validate stock on variant items and deduct inventory atomically
    final updatedProducts = List<ProductModel>.from(state.products);
    for (final cartItem in state.cartItems) {
      if (cartItem.variantId.isEmpty) continue;
      final pIdx = updatedProducts.indexWhere(
        (p) => p.id == cartItem.productId,
      );
      if (pIdx < 0) continue;
      final product = updatedProducts[pIdx];
      final vIdx = product.variants.indexWhere(
        (v) => v.id == cartItem.variantId,
      );
      if (vIdx < 0) continue;
      final variant = product.variants[vIdx];
      if (variant.availableStock < cartItem.quantity) {
        throw ValidationException(
          'Only ${variant.availableStock} left in stock for ${product.title} (${variant.title}).',
        );
      }
      final updatedVariants = List<ProductVariantModel>.from(product.variants);
      updatedVariants[vIdx] = variant.copyWith(
        availableStock: variant.availableStock - cartItem.quantity,
        reservedStock: variant.reservedStock + cartItem.quantity,
        soldQuantity: variant.soldQuantity + cartItem.quantity,
      );
      updatedProducts[pIdx] = product.copyWith(variants: updatedVariants);
    }

    final subtotal = state.cartSubtotalPkr;
    final couponDiscount = state.cartCouponDiscountPkr;
    final afterCoupon = (subtotal - couponDiscount).clamp(0, subtotal);
    final prepaidDiscount = paymentMethod == PaymentMethod.bankTransfer
        ? ((afterCoupon * state.settings.prepaidDiscountPercent) / 100).round()
        : 0;
    final deliveryFee = state.deliveryFeeFor(afterCoupon - prepaidDiscount);
    final total = (afterCoupon - prepaidDiscount + deliveryFee).clamp(
      0,
      99999999,
    );

    final now = DateTime.now();
    final seq = (1000 + state.orders.length + 1).toString();
    final orderNum =
        'NK-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-$seq';

    final order = OrderModel(
      id: orderNum,
      orderNumber: orderNum,
      userId: userId,
      customerName: customerName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      whatsapp: whatsapp.trim(),
      city: city,
      area: area.trim(),
      address: address.trim(),
      postalCode: postalCode.trim(),
      deliveryInstructions: deliveryInstructions.trim(),
      items: List<CartItemModel>.from(state.cartItems),
      subtotalPkr: subtotal,
      discountPkr: couponDiscount,
      couponCode: state.appliedCouponCode,
      prepaidDiscountPkr: prepaidDiscount,
      deliveryFeePkr: deliveryFee,
      totalPkr: total,
      paymentMethod: paymentMethod,
      paymentStatus: receiptFileName.isNotEmpty
          ? PaymentStatus.receiptUploaded
          : PaymentStatus.pending,
      orderStatus: OrderStatus.pending,
      receiptFileName: receiptFileName,
      createdAt: now,
      statusHistory: [
        OrderStatusHistoryEntry(
          status: OrderStatus.pending,
          timestamp: now,
          note: 'Order placed via ${paymentMethod.label}',
        ),
      ],
    );

    state = state.copyWith(
      products: updatedProducts,
      orders: [order, ...state.orders],
      cartItems: const [],
      appliedCouponCode: '',
      processedIdempotencyKeys: {
        ...state.processedIdempotencyKeys,
        idempotencyKey,
      },
    );
    _persistCart();
    return order;
  }

  // ---- REVIEWS & ENQUIRIES ----

  void submitReview({
    required String productId,
    required String authorName,
    required String city,
    required int rating,
    required String title,
    required String comment,
  }) {
    final review = ReviewModel(
      id: 'rev_${_uuid.v4().substring(0, 8)}',
      productId: productId,
      authorName: authorName.trim(),
      city: city,
      rating: rating.clamp(1, 5),
      title: title.trim(),
      comment: comment.trim(),
      createdAt: DateTime.now(),
      isVerifiedPurchase: true,
      isApproved: true,
    );
    state = state.copyWith(reviews: [review, ...state.reviews]);
  }

  CorporateEnquiryModel submitCorporateEnquiry({
    required String companyName,
    required String contactPerson,
    required String phone,
    required String email,
    required int quantity,
    required int budgetPkr,
    required String boxType,
    required String deliveryCity,
    required String requiredDate,
    String logoFileName = '',
    bool customBranding = true,
    String notes = '',
  }) {
    final enquiry = CorporateEnquiryModel(
      id: 'CORP-${DateTime.now().year}-${(state.corporateEnquiries.length + 1).toString().padLeft(2, '0')}',
      companyName: companyName.trim(),
      contactPerson: contactPerson.trim(),
      phone: phone.trim(),
      email: email.trim(),
      quantity: quantity,
      budgetPkr: budgetPkr,
      boxType: boxType,
      logoFileName: logoFileName,
      customBranding: customBranding,
      deliveryCity: deliveryCity,
      requiredDate: requiredDate.trim(),
      notes: notes.trim(),
      createdAt: DateTime.now(),
    );
    state = state.copyWith(
      corporateEnquiries: [enquiry, ...state.corporateEnquiries],
    );
    return enquiry;
  }

  WeddingEnquiryModel submitWeddingEnquiry({
    required String customerName,
    required String phone,
    required String eventType,
    required String eventDate,
    required int quantity,
    required int budgetPkr,
    required String packaging,
    required String theme,
    required String deliveryCity,
    String customMessage = '',
  }) {
    final enquiry = WeddingEnquiryModel(
      id: 'WED-${DateTime.now().year}-${(state.weddingEnquiries.length + 1).toString().padLeft(2, '0')}',
      customerName: customerName.trim(),
      phone: phone.trim(),
      eventType: eventType,
      eventDate: eventDate.trim(),
      quantity: quantity,
      budgetPkr: budgetPkr,
      packaging: packaging,
      theme: theme,
      customMessage: customMessage.trim(),
      deliveryCity: deliveryCity,
      createdAt: DateTime.now(),
    );
    state = state.copyWith(
      weddingEnquiries: [enquiry, ...state.weddingEnquiries],
    );
    return enquiry;
  }

  // ---- ADMIN MUTATIONS ----

  void upsertProduct(ProductModel product) {
    final next = List<ProductModel>.from(state.products);
    final idx = next.indexWhere((p) => p.id == product.id);
    if (idx >= 0) {
      next[idx] = product;
    } else {
      next.insert(0, product);
    }
    state = state.copyWith(products: next);
    _firestore?.collection('products').doc(product.id).set(product.toMap());
  }

  void deleteProduct(String productId) {
    state = state.copyWith(
      products: state.products.where((p) => p.id != productId).toList(),
    );
    _firestore?.collection('products').doc(productId).delete();
  }

  void upsertCategory(CategoryModel category) {
    final next = List<CategoryModel>.from(state.categories);
    final idx = next.indexWhere((c) => c.id == category.id);
    if (idx >= 0) {
      next[idx] = category;
    } else {
      next.add(category);
    }
    state = state.copyWith(categories: next);
    _firestore?.collection('categories').doc(category.id).set(category.toMap());
  }

  void upsertFlavour(FlavourModel flavour) {
    final next = List<FlavourModel>.from(state.flavours);
    final idx = next.indexWhere((f) => f.id == flavour.id);
    if (idx >= 0) {
      next[idx] = flavour;
    } else {
      next.add(flavour);
    }
    state = state.copyWith(flavours: next);
    _firestore?.collection('flavours').doc(flavour.id).set(flavour.toMap());
  }

  void adjustVariantStock(String productId, String variantId, int delta) {
    final next = state.products.map((p) {
      if (p.id != productId) return p;
      return p.copyWith(
        variants: p.variants.map((v) {
          if (v.id != variantId) return v;
          final nextStock = (v.availableStock + delta).clamp(0, 999999);
          return v.copyWith(availableStock: nextStock);
        }).toList(),
      );
    }).toList();
    state = state.copyWith(products: next);
  }

  void updateOrder({
    required String orderId,
    OrderStatus? orderStatus,
    PaymentStatus? paymentStatus,
    String? courier,
    String? trackingNumber,
    String? adminNotes,
    String note = '',
  }) {
    final next = state.orders.map((o) {
      if (o.id != orderId) return o;
      final nextHistory = List<OrderStatusHistoryEntry>.from(o.statusHistory);
      if (orderStatus != null && orderStatus != o.orderStatus) {
        nextHistory.add(
          OrderStatusHistoryEntry(
            status: orderStatus,
            timestamp: DateTime.now(),
            note: note.isEmpty
                ? 'Status updated to ${orderStatus.label}'
                : note,
            actor: 'Admin',
          ),
        );
      }
      return o.copyWith(
        orderStatus: orderStatus,
        paymentStatus: paymentStatus,
        courier: courier,
        trackingNumber: trackingNumber,
        adminNotes: adminNotes,
        statusHistory: nextHistory,
      );
    }).toList();
    state = state.copyWith(orders: next);
  }

  void updateCorporateEnquiry(
    String id, {
    EnquiryStatus? status,
    int? quotedAmountPkr,
    String? adminNotes,
  }) {
    state = state.copyWith(
      corporateEnquiries: state.corporateEnquiries
          .map(
            (e) => e.id == id
                ? e.copyWith(
                    status: status,
                    quotedAmountPkr: quotedAmountPkr,
                    adminNotes: adminNotes,
                  )
                : e,
          )
          .toList(),
    );
  }

  void updateWeddingEnquiry(
    String id, {
    EnquiryStatus? status,
    int? quotedAmountPkr,
    String? adminNotes,
  }) {
    state = state.copyWith(
      weddingEnquiries: state.weddingEnquiries
          .map(
            (e) => e.id == id
                ? e.copyWith(
                    status: status,
                    quotedAmountPkr: quotedAmountPkr,
                    adminNotes: adminNotes,
                  )
                : e,
          )
          .toList(),
    );
  }

  void addCoupon(CouponModel coupon) {
    final next = state.coupons
        .where((c) => c.code.toUpperCase() != coupon.code.toUpperCase())
        .toList();
    state = state.copyWith(coupons: [coupon, ...next]);
  }

  void toggleReviewApproval(String reviewId) {
    state = state.copyWith(
      reviews: state.reviews
          .map(
            (r) => r.id == reviewId ? r.copyWith(isApproved: !r.isApproved) : r,
          )
          .toList(),
    );
  }

  void addExpense(ExpenseModel expense) {
    state = state.copyWith(expenses: [expense, ...state.expenses]);
  }

  void addProductionBatch(ProductionBatchModel batch) {
    state = state.copyWith(
      productionBatches: [batch, ...state.productionBatches],
    );
  }

  void updateSettings(BusinessSettingsModel settings) {
    state = state.copyWith(settings: settings);
  }

  void upsertFaq(FaqModel faq) {
    final next = List<FaqModel>.from(state.faqs);
    final idx = next.indexWhere((f) => f.id == faq.id);
    if (idx >= 0) {
      next[idx] = faq;
    } else {
      next.add(faq);
    }
    state = state.copyWith(faqs: next);
  }

  /// Pushes current seed catalog into Cloud Firestore (useful for Emulator or initial setup).
  Future<int> seedFirestore() async {
    final db = _firestore;
    if (db == null) throw const FirebaseNotConfiguredException();
    final batch = db.batch();
    var count = 0;
    for (final c in state.categories) {
      batch.set(db.collection('categories').doc(c.id), c.toMap());
      count++;
    }
    for (final col in state.collections) {
      batch.set(db.collection('collections').doc(col.id), col.toMap());
      count++;
    }
    for (final f in state.flavours) {
      batch.set(db.collection('flavours').doc(f.id), f.toMap());
      count++;
    }
    for (final p in state.products) {
      batch.set(db.collection('products').doc(p.id), p.toMap());
      count++;
      for (final v in p.variants) {
        batch.set(db.collection('productVariants').doc(v.id), v.toMap());
        count++;
      }
    }
    for (final b in state.boxConfigurations) {
      batch.set(db.collection('boxConfigurations').doc(b.id), b.toMap());
      count++;
    }
    await batch.commit();
    return count;
  }
}

final storeProvider = NotifierProvider<StoreNotifier, StoreState>(
  StoreNotifier.new,
);
