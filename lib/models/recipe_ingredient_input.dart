class RecipeIngredientInput {
  final int id;
  final String name;
  final String quantity;
  final String unit;

  const RecipeIngredientInput({
    required this.id,
    this.name = '',
    this.quantity = '',
    this.unit = 'g',
  });

  RecipeIngredientInput copyWith({
    String? name,
    String? quantity,
    String? unit,
  }) {
    return RecipeIngredientInput(
      id: id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
    );
  }
}
