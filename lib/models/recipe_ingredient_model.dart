class RecipeIngredientModel {
  final String name;
  final String normalizedName;
  final double quantity;
  final String unit;

  const RecipeIngredientModel({
    required this.name,
    required this.normalizedName,
    required this.quantity,
    required this.unit,
  });

  factory RecipeIngredientModel.fromMap(Map<String, dynamic> map) {
    return RecipeIngredientModel(
      name: map['name'] as String,
      normalizedName: map['normalizedName'] as String,
      quantity: (map['quantity'] as num).toDouble(),
      unit: map['unit'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'normalizedName': normalizedName,
      'quantity': quantity,
      'unit': unit,
    };
  }
}
