class PackagingOption {
  const PackagingOption({
    required this.id,
    required this.name,
    required this.description,
    required this.extraCostPkr,
  });

  final String id;
  final String name;
  final String description;
  final int extraCostPkr;

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'description': description,
    'extraCostPkr': extraCostPkr,
  };

  factory PackagingOption.fromMap(Map<String, dynamic> map) {
    return PackagingOption(
      id: (map['id'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      extraCostPkr: (map['extraCostPkr'] as num?)?.toInt() ?? 0,
    );
  }
}

class BoxConfigurationModel {
  const BoxConfigurationModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.capacity,
    required this.basePricePkr,
    this.customizationFeePkr = 150,
    this.minQtyPerFlavour = 1,
    this.maxQtyPerFlavour = 24,
    this.packagingOptions = const [],
    this.allowCod = false,
    this.isActive = true,
    this.displayOrder = 0,
  });

  final String id;
  final String name;
  final String slug;
  final String description;
  final int capacity;
  final int basePricePkr;
  final int customizationFeePkr;
  final int minQtyPerFlavour;
  final int maxQtyPerFlavour;
  final List<PackagingOption> packagingOptions;
  final bool allowCod;
  final bool isActive;
  final int displayOrder;

  BoxConfigurationModel copyWith({
    String? name,
    String? description,
    int? capacity,
    int? basePricePkr,
    int? customizationFeePkr,
    int? minQtyPerFlavour,
    int? maxQtyPerFlavour,
    List<PackagingOption>? packagingOptions,
    bool? allowCod,
    bool? isActive,
  }) {
    return BoxConfigurationModel(
      id: id,
      name: name ?? this.name,
      slug: slug,
      description: description ?? this.description,
      capacity: capacity ?? this.capacity,
      basePricePkr: basePricePkr ?? this.basePricePkr,
      customizationFeePkr: customizationFeePkr ?? this.customizationFeePkr,
      minQtyPerFlavour: minQtyPerFlavour ?? this.minQtyPerFlavour,
      maxQtyPerFlavour: maxQtyPerFlavour ?? this.maxQtyPerFlavour,
      packagingOptions: packagingOptions ?? this.packagingOptions,
      allowCod: allowCod ?? this.allowCod,
      isActive: isActive ?? this.isActive,
      displayOrder: displayOrder,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'slug': slug,
    'description': description,
    'capacity': capacity,
    'basePricePkr': basePricePkr,
    'customizationFeePkr': customizationFeePkr,
    'minQtyPerFlavour': minQtyPerFlavour,
    'maxQtyPerFlavour': maxQtyPerFlavour,
    'packagingOptions': packagingOptions.map((e) => e.toMap()).toList(),
    'allowCod': allowCod,
    'isActive': isActive,
    'displayOrder': displayOrder,
  };

  factory BoxConfigurationModel.fromMap(Map<String, dynamic> map, String id) {
    return BoxConfigurationModel(
      id: id,
      name: (map['name'] as String?) ?? '',
      slug: (map['slug'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      capacity: (map['capacity'] as num?)?.toInt() ?? 12,
      basePricePkr: (map['basePricePkr'] as num?)?.toInt() ?? 0,
      customizationFeePkr: (map['customizationFeePkr'] as num?)?.toInt() ?? 0,
      minQtyPerFlavour: (map['minQtyPerFlavour'] as num?)?.toInt() ?? 1,
      maxQtyPerFlavour: (map['maxQtyPerFlavour'] as num?)?.toInt() ?? 24,
      packagingOptions:
          (map['packagingOptions'] as List<dynamic>?)
              ?.map((e) => PackagingOption.fromMap(e as Map<String, dynamic>))
              .toList() ??
          const [],
      allowCod: (map['allowCod'] as bool?) ?? false,
      isActive: (map['isActive'] as bool?) ?? true,
      displayOrder: (map['displayOrder'] as num?)?.toInt() ?? 0,
    );
  }
}

class CustomBoxSelection {
  const CustomBoxSelection({
    required this.boxConfigId,
    required this.boxName,
    required this.capacity,
    required this.flavourQuantities,
    required this.flavourNames,
    required this.packagingId,
    required this.packagingName,
    required this.packagingCostPkr,
    required this.giftMessage,
    required this.unitPricePkr,
  });

  final String boxConfigId;
  final String boxName;
  final int capacity;
  final Map<String, int> flavourQuantities;
  final Map<String, String> flavourNames;
  final String packagingId;
  final String packagingName;
  final int packagingCostPkr;
  final String giftMessage;
  final int unitPricePkr;

  String get summaryLine {
    final parts = flavourQuantities.entries
        .where((e) => e.value > 0)
        .map((e) => '${flavourNames[e.key] ?? e.key} ×${e.value}')
        .join(' · ');
    return '$boxName ($capacity dates) · $packagingName${parts.isNotEmpty ? ' — $parts' : ''}';
  }

  Map<String, dynamic> toMap() => {
    'boxConfigId': boxConfigId,
    'boxName': boxName,
    'capacity': capacity,
    'flavourQuantities': flavourQuantities,
    'flavourNames': flavourNames,
    'packagingId': packagingId,
    'packagingName': packagingName,
    'packagingCostPkr': packagingCostPkr,
    'giftMessage': giftMessage,
    'unitPricePkr': unitPricePkr,
  };

  factory CustomBoxSelection.fromMap(Map<String, dynamic> map) {
    return CustomBoxSelection(
      boxConfigId: (map['boxConfigId'] as String?) ?? '',
      boxName: (map['boxName'] as String?) ?? '',
      capacity: (map['capacity'] as num?)?.toInt() ?? 12,
      flavourQuantities:
          (map['flavourQuantities'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, (v as num).toInt()),
          ) ??
          const {},
      flavourNames:
          (map['flavourNames'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, v.toString()),
          ) ??
          const {},
      packagingId: (map['packagingId'] as String?) ?? '',
      packagingName: (map['packagingName'] as String?) ?? '',
      packagingCostPkr: (map['packagingCostPkr'] as num?)?.toInt() ?? 0,
      giftMessage: (map['giftMessage'] as String?) ?? '',
      unitPricePkr: (map['unitPricePkr'] as num?)?.toInt() ?? 0,
    );
  }
}

class BundleModel {
  const BundleModel({
    required this.id,
    required this.title,
    required this.slug,
    required this.description,
    required this.includedItemsSummary,
    required this.regularTotalPkr,
    required this.bundlePricePkr,
    this.badgeText = '',
    this.accentHex = 0xFF6E1F2A,
    this.isFeatured = false,
    this.isActive = true,
  });

  final String id;
  final String title;
  final String slug;
  final String description;
  final List<String> includedItemsSummary;
  final int regularTotalPkr;
  final int bundlePricePkr;
  final String badgeText;
  final int accentHex;
  final bool isFeatured;
  final bool isActive;

  int get savingsPkr => regularTotalPkr - bundlePricePkr;
}
