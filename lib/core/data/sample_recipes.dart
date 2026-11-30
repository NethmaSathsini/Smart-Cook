import '../../models/recipe_model.dart';
import '../../models/recipe_ingredient_model.dart';

class SampleRecipes {
  SampleRecipes._();

  static final List<RecipeModel> featuredRecipes = List.unmodifiable([
    RecipeModel(
      id: 'recipe_001',
      name: 'Vegetable Fried Rice',
      description: 'A quick and delicious rice recipe with fresh vegetables.',
      category: 'Lunch',
      difficulty: 'Easy',
      prepTime: 10,
      cookTime: 15,
      servings: 2,
      imagePath: '',
      source: 'default',
      ingredients: const [
        RecipeIngredientModel(
          name: 'Cooked Rice',
          normalizedName: 'cooked rice',
          quantity: 2,
          unit: 'cups',
        ),
        RecipeIngredientModel(
          name: 'Carrot',
          normalizedName: 'carrot',
          quantity: 1,
          unit: 'piece',
        ),
        RecipeIngredientModel(
          name: 'Green Peas',
          normalizedName: 'green peas',
          quantity: 0.5,
          unit: 'cup',
        ),
        RecipeIngredientModel(
          name: 'Oil',
          normalizedName: 'oil',
          quantity: 2,
          unit: 'tbsp',
        ),
        RecipeIngredientModel(
          name: 'Salt',
          normalizedName: 'salt',
          quantity: 0.5,
          unit: 'tsp',
        ),
      ],
      instructions: const [
        'Wash and chop the carrot into small pieces.',
        'Heat the oil in a frying pan.',
        'Add the carrot and green peas and cook until tender.',
        'Add the cooked rice and mix well.',
        'Add salt and stir-fry until thoroughly heated.',
        'Serve warm.',
      ],
    ),
    RecipeModel(
      id: 'recipe_002',
      name: 'Vegetable Pasta',
      description: 'A simple pasta recipe made with colourful vegetables.',
      category: 'Dinner',
      difficulty: 'Easy',
      prepTime: 10,
      cookTime: 20,
      servings: 2,
      imagePath: '',
      source: 'default',
      ingredients: const [
        RecipeIngredientModel(
          name: 'Pasta',
          normalizedName: 'pasta',
          quantity: 200,
          unit: 'g',
        ),
        RecipeIngredientModel(
          name: 'Carrot',
          normalizedName: 'carrot',
          quantity: 1,
          unit: 'piece',
        ),
        RecipeIngredientModel(
          name: 'Bell Pepper',
          normalizedName: 'bell pepper',
          quantity: 1,
          unit: 'piece',
        ),
        RecipeIngredientModel(
          name: 'Tomato',
          normalizedName: 'tomato',
          quantity: 2,
          unit: 'pieces',
        ),
        RecipeIngredientModel(
          name: 'Oil',
          normalizedName: 'oil',
          quantity: 2,
          unit: 'tbsp',
        ),
        RecipeIngredientModel(
          name: 'Salt',
          normalizedName: 'salt',
          quantity: 0.5,
          unit: 'tsp',
        ),
      ],
      instructions: const [
        'Cook the pasta according to the package instructions.',
        'Wash and chop the vegetables.',
        'Heat the oil in a frying pan.',
        'Add the vegetables and cook until tender.',
        'Add the cooked pasta and salt.',
        'Mix well and serve warm.',
      ],
    ),
  ]);
}
