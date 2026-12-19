class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    this.imageUrl = '',
    this.displayOrder = 0,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String slug;
  final String description;
  final String imageUrl;
  final int displayOrder;
  final bool isActive;

  CategoryModel copyWith({
    String? name,
    String? slug,
    String? description,
    String? imageUrl,
    int? displayOrder,
    bool? isActive,
  }) {
    return CategoryModel(
      id: id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      displayOrder: displayOrder ?? this.displayOrder,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'slug': slug,
    'description': description,
    'imageUrl': imageUrl,
    'displayOrder': displayOrder,
    'isActive': isActive,
  };

  factory CategoryModel.fromMap(Map<String, dynamic> map, String id) {
    return CategoryModel(
      id: id,
      name: (map['name'] as String?) ?? '',
      slug: (map['slug'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      imageUrl: (map['imageUrl'] as String?) ?? '',
      displayOrder: (map['displayOrder'] as num?)?.toInt() ?? 0,
      isActive: (map['isActive'] as bool?) ?? true,
    );
  }
}

class CollectionModel {
  const CollectionModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    this.bannerUrl = '',
    this.displayOrder = 0,
    this.isFeatured = false,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String slug;
  final String description;
  final String bannerUrl;
  final int displayOrder;
  final bool isFeatured;
  final bool isActive;

  CollectionModel copyWith({
    String? name,
    String? slug,
    String? description,
    String? bannerUrl,
    int? displayOrder,
    bool? isFeatured,
    bool? isActive,
  }) {
    return CollectionModel(
      id: id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      displayOrder: displayOrder ?? this.displayOrder,
      isFeatured: isFeatured ?? this.isFeatured,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'slug': slug,
    'description': description,
    'bannerUrl': bannerUrl,
    'displayOrder': displayOrder,
    'isFeatured': isFeatured,
    'isActive': isActive,
  };

  factory CollectionModel.fromMap(Map<String, dynamic> map, String id) {
    return CollectionModel(
      id: id,
      name: (map['name'] as String?) ?? '',
      slug: (map['slug'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      bannerUrl: (map['bannerUrl'] as String?) ?? '',
      displayOrder: (map['displayOrder'] as num?)?.toInt() ?? 0,
      isFeatured: (map['isFeatured'] as bool?) ?? false,
      isActive: (map['isActive'] as bool?) ?? true,
    );
  }
}

class FlavourModel {
  const FlavourModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.shortDescription,
    required this.pricePerPiecePkr,
    this.costPerPiecePkr = 45,
    this.imageUrl = '',
    this.accentHex = 0xFF6E1F2A,
    this.allergens = const [],
    this.ingredients = '',
    this.caloriesPerPiece = 80,
    this.isNew = false,
    this.isAvailable = true,
    this.stockPieces = 500,
    this.displayOrder = 0,
  });

  final String id;
  final String name;
  final String slug;
  final String shortDescription;
  final int pricePerPiecePkr;
  final int costPerPiecePkr;
  final String imageUrl;
  final int accentHex;
  final List<String> allergens;
  final String ingredients;
  final int caloriesPerPiece;
  final bool isNew;
  final bool isAvailable;
  final int stockPieces;
  final int displayOrder;

  FlavourModel copyWith({
    String? name,
    String? slug,
    String? shortDescription,
    int? pricePerPiecePkr,
    int? costPerPiecePkr,
    String? imageUrl,
    int? accentHex,
    List<String>? allergens,
    String? ingredients,
    int? caloriesPerPiece,
    bool? isNew,
    bool? isAvailable,
    int? stockPieces,
    int? displayOrder,
  }) {
    return FlavourModel(
      id: id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      shortDescription: shortDescription ?? this.shortDescription,
      pricePerPiecePkr: pricePerPiecePkr ?? this.pricePerPiecePkr,
      costPerPiecePkr: costPerPiecePkr ?? this.costPerPiecePkr,
      imageUrl: imageUrl ?? this.imageUrl,
      accentHex: accentHex ?? this.accentHex,
      allergens: allergens ?? this.allergens,
      ingredients: ingredients ?? this.ingredients,
      caloriesPerPiece: caloriesPerPiece ?? this.caloriesPerPiece,
      isNew: isNew ?? this.isNew,
      isAvailable: isAvailable ?? this.isAvailable,
      stockPieces: stockPieces ?? this.stockPieces,
      displayOrder: displayOrder ?? this.displayOrder,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'slug': slug,
    'shortDescription': shortDescription,
    'pricePerPiecePkr': pricePerPiecePkr,
    'costPerPiecePkr': costPerPiecePkr,
    'imageUrl': imageUrl,
    'accentHex': accentHex,
    'allergens': allergens,
    'ingredients': ingredients,
    'caloriesPerPiece': caloriesPerPiece,
    'isNew': isNew,
    'isAvailable': isAvailable,
    'stockPieces': stockPieces,
    'displayOrder': displayOrder,
  };

  factory FlavourModel.fromMap(Map<String, dynamic> map, String id) {
    return FlavourModel(
      id: id,
      name: (map['name'] as String?) ?? '',
      slug: (map['slug'] as String?) ?? '',
      shortDescription: (map['shortDescription'] as String?) ?? '',
      pricePerPiecePkr: (map['pricePerPiecePkr'] as num?)?.toInt() ?? 100,
      costPerPiecePkr: (map['costPerPiecePkr'] as num?)?.toInt() ?? 45,
      imageUrl: (map['imageUrl'] as String?) ?? '',
      accentHex: (map['accentHex'] as num?)?.toInt() ?? 0xFF6E1F2A,
      allergens:
          (map['allergens'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      ingredients: (map['ingredients'] as String?) ?? '',
      caloriesPerPiece: (map['caloriesPerPiece'] as num?)?.toInt() ?? 80,
      isNew: (map['isNew'] as bool?) ?? false,
      isAvailable: (map['isAvailable'] as bool?) ?? true,
      stockPieces: (map['stockPieces'] as num?)?.toInt() ?? 0,
      displayOrder: (map['displayOrder'] as num?)?.toInt() ?? 0,
    );
  }
}
