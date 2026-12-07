class IngredientModel {
  final String id;
  final String name;
  final String normalizedName;
  final double quantity;
  final String unit;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int version;

  const IngredientModel({
    required this.id,
    required this.name,
    required this.normalizedName,
    required this.quantity,
    required this.unit,
    this.createdAt,
    this.updatedAt,
    this.version = 1,
  });

  factory IngredientModel.fromMap({
    required String id,
    required Map<String, dynamic> map,
  }) {
    return IngredientModel(
      id: id,
      name: map['name'] as String,
      normalizedName: map['normalizedName'] as String,
      quantity: (map['quantity'] as num).toDouble(),
      unit: map['unit'] as String,
      createdAt: map['createdAt'] as DateTime?,
      updatedAt: map['updatedAt'] as DateTime?,
      version: (map['version'] as int?) ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'normalizedName': normalizedName,
      'quantity': quantity,
      'unit': unit,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'version': version,
    };
  }

  IngredientModel copyWith({
    String? name,
    String? normalizedName,
    double? quantity,
    String? unit,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? version,
  }) {
    return IngredientModel(
      id: id,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
    );
  }

  static String normalizeName(String name) {
    return name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }
}
