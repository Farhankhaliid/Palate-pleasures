enum ProductType {
  dates,
  granola,
  seeds,
  giftBox,
  bundle,
  customBox;

  static ProductType fromString(String? value) {
    return switch (value) {
      'granola' => ProductType.granola,
      'seeds' => ProductType.seeds,
      'gift_box' || 'giftBox' => ProductType.giftBox,
      'bundle' => ProductType.bundle,
      'custom_box' || 'customBox' => ProductType.customBox,
      _ => ProductType.dates,
    };
  }
}

class ProductVariantModel {
  const ProductVariantModel({
    required this.id,
    required this.productId,
    required this.title,
    required this.sku,
    required this.regularPricePkr,
    this.salePricePkr,
    this.costPricePkr = 0,
    this.boxSize = '',
    this.flavourName = '',
    this.weightGrams = 0,
    this.availableStock = 25,
    this.reservedStock = 0,
    this.soldQuantity = 0,
    this.lowStockThreshold = 5,
    this.isActive = true,
  });

  final String id;
  final String productId;
  final String title;
  final String sku;
  final int regularPricePkr;
  final int? salePricePkr;
  final int costPricePkr;
  final String boxSize;
  final String flavourName;
  final int weightGrams;
  final int availableStock;
  final int reservedStock;
  final int soldQuantity;
  final int lowStockThreshold;
  final bool isActive;

  int get effectivePricePkr => salePricePkr ?? regularPricePkr;
  bool get inStock => isActive && availableStock > 0;
  bool get isLowStock => availableStock <= lowStockThreshold;

  ProductVariantModel copyWith({
    String? title,
    String? sku,
    int? regularPricePkr,
    int? salePricePkr,
    int? costPricePkr,
    String? boxSize,
    String? flavourName,
    int? weightGrams,
    int? availableStock,
    int? reservedStock,
    int? soldQuantity,
    int? lowStockThreshold,
    bool? isActive,
  }) {
    return ProductVariantModel(
      id: id,
      productId: productId,
      title: title ?? this.title,
      sku: sku ?? this.sku,
      regularPricePkr: regularPricePkr ?? this.regularPricePkr,
      salePricePkr: salePricePkr ?? this.salePricePkr,
      costPricePkr: costPricePkr ?? this.costPricePkr,
      boxSize: boxSize ?? this.boxSize,
      flavourName: flavourName ?? this.flavourName,
      weightGrams: weightGrams ?? this.weightGrams,
      availableStock: availableStock ?? this.availableStock,
      reservedStock: reservedStock ?? this.reservedStock,
      soldQuantity: soldQuantity ?? this.soldQuantity,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() => {
    'productId': productId,
    'title': title,
    'sku': sku,
    'regularPricePkr': regularPricePkr,
    'salePricePkr': salePricePkr,
    'costPricePkr': costPricePkr,
    'boxSize': boxSize,
    'flavourName': flavourName,
    'weightGrams': weightGrams,
    'availableStock': availableStock,
    'reservedStock': reservedStock,
    'soldQuantity': soldQuantity,
    'lowStockThreshold': lowStockThreshold,
    'isActive': isActive,
  };

  factory ProductVariantModel.fromMap(Map<String, dynamic> map, String id) {
    return ProductVariantModel(
      id: id,
      productId: (map['productId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      sku: (map['sku'] as String?) ?? '',
      regularPricePkr: (map['regularPricePkr'] as num?)?.toInt() ?? 0,
      salePricePkr: (map['salePricePkr'] as num?)?.toInt(),
      costPricePkr: (map['costPricePkr'] as num?)?.toInt() ?? 0,
      boxSize: (map['boxSize'] as String?) ?? '',
      flavourName: (map['flavourName'] as String?) ?? '',
      weightGrams: (map['weightGrams'] as num?)?.toInt() ?? 0,
      availableStock: (map['availableStock'] as num?)?.toInt() ?? 0,
      reservedStock: (map['reservedStock'] as num?)?.toInt() ?? 0,
      soldQuantity: (map['soldQuantity'] as num?)?.toInt() ?? 0,
      lowStockThreshold: (map['lowStockThreshold'] as num?)?.toInt() ?? 5,
      isActive: (map['isActive'] as bool?) ?? true,
    );
  }
}

class ProductModel {
  const ProductModel({
    required this.id,
    required this.title,
    required this.slug,
    required this.shortDescription,
    required this.description,
    required this.categoryId,
    required this.regularPricePkr,
    required this.sku,
    this.collectionIds = const [],
    this.productType = ProductType.dates,
    this.salePricePkr,
    this.costPricePkr = 0,
    this.images = const [],
    this.videoUrl = '',
    this.badgeText = '',
    this.packSubtitle = '',
    this.accentHex = 0xFF6E1F2A,
    this.ingredients = '',
    this.allergens = const [],
    this.nutritionFacts = const {},
    this.storageInfo =
        'Store in a cool, dry place below 22°C. Refrigerate during peak summer and bring to room temperature 10 minutes before serving.',
    this.shelfLife = '45 days from production date',
    this.ratingAverage = 4.9,
    this.ratingCount = 24,
    this.isPublished = true,
    this.isFeatured = false,
    this.isBestseller = false,
    this.bestsellerRank = 99,
    this.allowCod = true,
    this.variants = const [],
    this.seoTitle = '',
    this.seoDescription = '',
  });

  final String id;
  final String title;
  final String slug;
  final String shortDescription;
  final String description;
  final String categoryId;
  final List<String> collectionIds;
  final ProductType productType;
  final int regularPricePkr;
  final int? salePricePkr;
  final int costPricePkr;
  final String sku;
  final List<String> images;
  final String videoUrl;
  final String badgeText;
  final String packSubtitle;
  final int accentHex;
  final String ingredients;
  final List<String> allergens;
  final Map<String, String> nutritionFacts;
  final String storageInfo;
  final String shelfLife;
  final double ratingAverage;
  final int ratingCount;
  final bool isPublished;
  final bool isFeatured;
  final bool isBestseller;
  final int bestsellerRank;
  final bool allowCod;
  final List<ProductVariantModel> variants;
  final String seoTitle;
  final String seoDescription;

  int get effectivePricePkr => salePricePkr ?? regularPricePkr;
  bool get hasDiscount =>
      salePricePkr != null && salePricePkr! < regularPricePkr;
  int get totalAvailableStock => variants.isEmpty
      ? 25
      : variants.fold(0, (sum, v) => sum + v.availableStock);
  bool get inStock => totalAvailableStock > 0;

  ProductModel copyWith({
    String? title,
    String? slug,
    String? shortDescription,
    String? description,
    String? categoryId,
    List<String>? collectionIds,
    ProductType? productType,
    int? regularPricePkr,
    int? salePricePkr,
    int? costPricePkr,
    String? sku,
    List<String>? images,
    String? videoUrl,
    String? badgeText,
    String? packSubtitle,
    int? accentHex,
    String? ingredients,
    List<String>? allergens,
    Map<String, String>? nutritionFacts,
    String? storageInfo,
    String? shelfLife,
    double? ratingAverage,
    int? ratingCount,
    bool? isPublished,
    bool? isFeatured,
    bool? isBestseller,
    int? bestsellerRank,
    bool? allowCod,
    List<ProductVariantModel>? variants,
    String? seoTitle,
    String? seoDescription,
  }) {
    return ProductModel(
      id: id,
      title: title ?? this.title,
      slug: slug ?? this.slug,
      shortDescription: shortDescription ?? this.shortDescription,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      collectionIds: collectionIds ?? this.collectionIds,
      productType: productType ?? this.productType,
      regularPricePkr: regularPricePkr ?? this.regularPricePkr,
      salePricePkr: salePricePkr ?? this.salePricePkr,
      costPricePkr: costPricePkr ?? this.costPricePkr,
      sku: sku ?? this.sku,
      images: images ?? this.images,
      videoUrl: videoUrl ?? this.videoUrl,
      badgeText: badgeText ?? this.badgeText,
      packSubtitle: packSubtitle ?? this.packSubtitle,
      accentHex: accentHex ?? this.accentHex,
      ingredients: ingredients ?? this.ingredients,
      allergens: allergens ?? this.allergens,
      nutritionFacts: nutritionFacts ?? this.nutritionFacts,
      storageInfo: storageInfo ?? this.storageInfo,
      shelfLife: shelfLife ?? this.shelfLife,
      ratingAverage: ratingAverage ?? this.ratingAverage,
      ratingCount: ratingCount ?? this.ratingCount,
      isPublished: isPublished ?? this.isPublished,
      isFeatured: isFeatured ?? this.isFeatured,
      isBestseller: isBestseller ?? this.isBestseller,
      bestsellerRank: bestsellerRank ?? this.bestsellerRank,
      allowCod: allowCod ?? this.allowCod,
      variants: variants ?? this.variants,
      seoTitle: seoTitle ?? this.seoTitle,
      seoDescription: seoDescription ?? this.seoDescription,
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'slug': slug,
    'shortDescription': shortDescription,
    'description': description,
    'categoryId': categoryId,
    'collectionIds': collectionIds,
    'productType': productType.name,
    'regularPricePkr': regularPricePkr,
    'salePricePkr': salePricePkr,
    'costPricePkr': costPricePkr,
    'sku': sku,
    'images': images,
    'videoUrl': videoUrl,
    'badgeText': badgeText,
    'packSubtitle': packSubtitle,
    'accentHex': accentHex,
    'ingredients': ingredients,
    'allergens': allergens,
    'nutritionFacts': nutritionFacts,
    'storageInfo': storageInfo,
    'shelfLife': shelfLife,
    'ratingAverage': ratingAverage,
    'ratingCount': ratingCount,
    'isPublished': isPublished,
    'isFeatured': isFeatured,
    'isBestseller': isBestseller,
    'bestsellerRank': bestsellerRank,
    'allowCod': allowCod,
    'seoTitle': seoTitle,
    'seoDescription': seoDescription,
  };

  factory ProductModel.fromMap(
    Map<String, dynamic> map,
    String id, {
    List<ProductVariantModel> variants = const [],
  }) {
    return ProductModel(
      id: id,
      title: (map['title'] as String?) ?? '',
      slug: (map['slug'] as String?) ?? '',
      shortDescription: (map['shortDescription'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      categoryId: (map['categoryId'] as String?) ?? '',
      collectionIds:
          (map['collectionIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      productType: ProductType.fromString(map['productType'] as String?),
      regularPricePkr: (map['regularPricePkr'] as num?)?.toInt() ?? 0,
      salePricePkr: (map['salePricePkr'] as num?)?.toInt(),
      costPricePkr: (map['costPricePkr'] as num?)?.toInt() ?? 0,
      sku: (map['sku'] as String?) ?? '',
      images:
          (map['images'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      videoUrl: (map['videoUrl'] as String?) ?? '',
      badgeText: (map['badgeText'] as String?) ?? '',
      packSubtitle: (map['packSubtitle'] as String?) ?? '',
      accentHex: (map['accentHex'] as num?)?.toInt() ?? 0xFF6E1F2A,
      ingredients: (map['ingredients'] as String?) ?? '',
      allergens:
          (map['allergens'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      nutritionFacts:
          (map['nutritionFacts'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, v.toString()),
          ) ??
          const {},
      storageInfo: (map['storageInfo'] as String?) ?? '',
      shelfLife: (map['shelfLife'] as String?) ?? '',
      ratingAverage: (map['ratingAverage'] as num?)?.toDouble() ?? 4.8,
      ratingCount: (map['ratingCount'] as num?)?.toInt() ?? 0,
      isPublished: (map['isPublished'] as bool?) ?? true,
      isFeatured: (map['isFeatured'] as bool?) ?? false,
      isBestseller: (map['isBestseller'] as bool?) ?? false,
      bestsellerRank: (map['bestsellerRank'] as num?)?.toInt() ?? 99,
      allowCod: (map['allowCod'] as bool?) ?? true,
      variants: variants,
      seoTitle: (map['seoTitle'] as String?) ?? '',
      seoDescription: (map['seoDescription'] as String?) ?? '',
    );
  }
}
