import 'recipe_ingredient_model.dart';

class RecipeModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final String difficulty;
  final int prepTime;
  final int cookTime;
  final int servings;
  final String imagePath;
  final List<RecipeIngredientModel> ingredients;
  final List<String> instructions;
  final String source;
  final String? ownerId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int version;

  RecipeModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.prepTime,
    required this.cookTime,
    required this.servings,
    required this.imagePath,
    required List<RecipeIngredientModel> ingredients,
    required List<String> instructions,
    required this.source,
    this.ownerId,
    this.createdAt,
    this.updatedAt,
    this.version = 1,
  }) : ingredients = List.unmodifiable(ingredients),
       instructions = List.unmodifiable(instructions);

  int get totalTime => prepTime + cookTime;

  bool get isPersonal => source == 'personal';

  bool get isDefault => source == 'default';

  factory RecipeModel.fromMap({
    required String id,
    required String source,
    required Map<String, dynamic> map,
  }) {
    return RecipeModel(
      id: id,
      name: map['name'] as String,
      description: map['description'] as String,
      category: map['category'] as String,
      difficulty: map['difficulty'] as String,
      prepTime: map['prepTime'] as int,
      cookTime: map['cookTime'] as int,
      servings: map['servings'] as int,
      imagePath: map['imagePath'] as String,
      ingredients: (map['ingredients'] as List)
          .map(
            (item) => RecipeIngredientModel.fromMap(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      instructions: List<String>.from(map['instructions'] as List),
      source: source,
      ownerId: map['ownerId'] as String?,
      createdAt: map['createdAt'] as DateTime?,
      updatedAt: map['updatedAt'] as DateTime?,
      version: map['version'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'category': category,
      'difficulty': difficulty,
      'prepTime': prepTime,
      'cookTime': cookTime,
      'servings': servings,
      'imagePath': imagePath,
      'ingredients': ingredients
          .map((ingredient) => ingredient.toMap())
          .toList(),
      'instructions': instructions,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      if (isPersonal) 'ownerId': ownerId,
      if (isPersonal) 'version': version,
    };
  }
}
