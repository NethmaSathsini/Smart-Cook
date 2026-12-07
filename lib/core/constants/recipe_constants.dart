class RecipeConstants {
  RecipeConstants._();

  static const List<String> categories = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snacks',
    'Desserts',
    'Beverages',
    'Other',
  ];

  static const List<String> difficulties = ['Easy', 'Medium', 'Hard'];

  static const List<String> units = [
    'g',
    'kg',
    'ml',
    'l',
    'cup',
    'tbsp',
    'tsp',
    'piece',
    'pinch',
    'clove',
    'slice',
    'Other',
  ];

  static const int minServings = 1;
  static const int maxServings = 12;
  static const int defaultServings = 2;

  static const int maxRecipeNameLength = 100;
  static const int maxDescriptionLength = 500;
}
