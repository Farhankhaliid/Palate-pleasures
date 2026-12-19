import 'package:nakhla_store/domain/models/box_and_bundle_models.dart';

class CartItemModel {
  const CartItemModel({
    required this.id,
    required this.productId,
    required this.title,
    required this.sku,
    required this.unitPricePkr,
    required this.regularPricePkr,
    required this.quantity,
    this.variantId = '',
    this.variantTitle = '',
    this.costPricePkr = 0,
    this.accentHex = 0xFF6E1F2A,
    this.imageUrl = '',
    this.allowCod = true,
    this.customBox,
  });

  final String id;
  final String productId;
  final String title;
  final String sku;
  final int unitPricePkr;
  final int regularPricePkr;
  final int quantity;
  final String variantId;
  final String variantTitle;
  final int costPricePkr;
  final int accentHex;
  final String imageUrl;
  final bool allowCod;
  final CustomBoxSelection? customBox;

  int get lineTotalPkr => unitPricePkr * quantity;
  int get lineSavingsPkr =>
      ((regularPricePkr - unitPricePkr).clamp(0, 9999999)) * quantity;
  bool get isCustomBox => customBox != null;

  CartItemModel copyWith({int? quantity, CustomBoxSelection? customBox}) {
    return CartItemModel(
      id: id,
      productId: productId,
      title: title,
      sku: sku,
      unitPricePkr: customBox?.unitPricePkr ?? unitPricePkr,
      regularPricePkr: customBox?.unitPricePkr ?? regularPricePkr,
      quantity: quantity ?? this.quantity,
      variantId: variantId,
      variantTitle: variantTitle,
      costPricePkr: costPricePkr,
      accentHex: accentHex,
      imageUrl: imageUrl,
      allowCod: allowCod,
      customBox: customBox ?? this.customBox,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'productId': productId,
    'title': title,
    'sku': sku,
    'unitPricePkr': unitPricePkr,
    'regularPricePkr': regularPricePkr,
    'quantity': quantity,
    'variantId': variantId,
    'variantTitle': variantTitle,
    'costPricePkr': costPricePkr,
    'accentHex': accentHex,
    'imageUrl': imageUrl,
    'allowCod': allowCod,
    if (customBox != null) 'customBox': customBox!.toMap(),
  };

  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    return CartItemModel(
      id: (map['id'] as String?) ?? '',
      productId: (map['productId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      sku: (map['sku'] as String?) ?? '',
      unitPricePkr: (map['unitPricePkr'] as num?)?.toInt() ?? 0,
      regularPricePkr: (map['regularPricePkr'] as num?)?.toInt() ?? 0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      variantId: (map['variantId'] as String?) ?? '',
      variantTitle: (map['variantTitle'] as String?) ?? '',
      costPricePkr: (map['costPricePkr'] as num?)?.toInt() ?? 0,
      accentHex: (map['accentHex'] as num?)?.toInt() ?? 0xFF6E1F2A,
      imageUrl: (map['imageUrl'] as String?) ?? '',
      allowCod: (map['allowCod'] as bool?) ?? true,
      customBox: map['customBox'] != null
          ? CustomBoxSelection.fromMap(map['customBox'] as Map<String, dynamic>)
          : null,
    );
  }
}

enum CouponType { percentage, fixed }

class CouponModel {
  const CouponModel({
    required this.code,
    required this.type,
    required this.value,
    this.minOrderPkr = 0,
    this.maxDiscountPkr = 10000,
    this.usageLimit = 500,
    this.usedCount = 0,
    this.isActive = true,
    this.description = '',
  });

  final String code;
  final CouponType type;
  final int value;
  final int minOrderPkr;
  final int maxDiscountPkr;
  final int usageLimit;
  final int usedCount;
  final bool isActive;
  final String description;

  int calculateDiscount(int subtotalPkr) {
    if (!isActive || subtotalPkr < minOrderPkr || usedCount >= usageLimit) {
      return 0;
    }
    if (type == CouponType.fixed) {
      return value.clamp(0, subtotalPkr);
    }
    final raw = ((subtotalPkr * value) / 100).round();
    return raw.clamp(0, maxDiscountPkr).clamp(0, subtotalPkr);
  }
}

enum PaymentMethod {
  cod('Cash on Delivery'),
  bankTransfer('Bank Transfer (10% Extra Off)'),
  easypaisa('Easypaisa'),
  jazzCash('JazzCash');

  const PaymentMethod(this.label);
  final String label;
}

enum PaymentStatus {
  pending('Pending'),
  receiptUploaded('Receipt Uploaded'),
  verified('Verified'),
  failed('Failed'),
  refunded('Refunded');

  const PaymentStatus(this.label);
  final String label;
}

enum OrderStatus {
  pending('Pending'),
  confirmed('Confirmed'),
  processing('Processing'),
  preparing('Preparing'),
  packed('Packed'),
  shipped('Shipped'),
  delivered('Delivered'),
  completed('Completed'),
  cancelled('Cancelled'),
  failedDelivery('Failed Delivery'),
  returned('Returned'),
  refunded('Refunded');

  const OrderStatus(this.label);
  final String label;
}

class OrderStatusHistoryEntry {
  const OrderStatusHistoryEntry({
    required this.status,
    required this.timestamp,
    this.note = '',
    this.actor = 'System',
  });

  final OrderStatus status;
  final DateTime timestamp;
  final String note;
  final String actor;
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.email,
    required this.phone,
    required this.whatsapp,
    required this.city,
    required this.area,
    required this.address,
    required this.items,
    required this.subtotalPkr,
    required this.discountPkr,
    required this.prepaidDiscountPkr,
    required this.deliveryFeePkr,
    required this.totalPkr,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.orderStatus,
    required this.createdAt,
    this.userId,
    this.postalCode = '',
    this.deliveryInstructions = '',
    this.couponCode = '',
    this.receiptFileName = '',
    this.courier = '',
    this.trackingNumber = '',
    this.courierCostPkr = 220,
    this.adminNotes = '',
    this.statusHistory = const [],
  });

  final String id;
  final String orderNumber;
  final String? userId;
  final String customerName;
  final String email;
  final String phone;
  final String whatsapp;
  final String city;
  final String area;
  final String address;
  final String postalCode;
  final String deliveryInstructions;
  final List<CartItemModel> items;
  final int subtotalPkr;
  final int discountPkr;
  final int prepaidDiscountPkr;
  final int deliveryFeePkr;
  final int totalPkr;
  final String couponCode;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final OrderStatus orderStatus;
  final String receiptFileName;
  final String courier;
  final String trackingNumber;
  final int courierCostPkr;
  final String adminNotes;
  final DateTime createdAt;
  final List<OrderStatusHistoryEntry> statusHistory;

  int get estimatedCogsPkr => items.fold(
    0,
    (sum, item) =>
        sum +
        ((item.costPricePkr > 0
                ? item.costPricePkr
                : (item.unitPricePkr * 0.45).round()) *
            item.quantity),
  );

  OrderModel copyWith({
    PaymentStatus? paymentStatus,
    OrderStatus? orderStatus,
    String? courier,
    String? trackingNumber,
    String? adminNotes,
    List<OrderStatusHistoryEntry>? statusHistory,
  }) {
    return OrderModel(
      id: id,
      orderNumber: orderNumber,
      userId: userId,
      customerName: customerName,
      email: email,
      phone: phone,
      whatsapp: whatsapp,
      city: city,
      area: area,
      address: address,
      postalCode: postalCode,
      deliveryInstructions: deliveryInstructions,
      items: items,
      subtotalPkr: subtotalPkr,
      discountPkr: discountPkr,
      prepaidDiscountPkr: prepaidDiscountPkr,
      deliveryFeePkr: deliveryFeePkr,
      totalPkr: totalPkr,
      couponCode: couponCode,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      orderStatus: orderStatus ?? this.orderStatus,
      receiptFileName: receiptFileName,
      courier: courier ?? this.courier,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      courierCostPkr: courierCostPkr,
      adminNotes: adminNotes ?? this.adminNotes,
      createdAt: createdAt,
      statusHistory: statusHistory ?? this.statusHistory,
    );
  }
}
