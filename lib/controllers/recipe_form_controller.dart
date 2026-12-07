import 'package:flutter/foundation.dart';

import '../core/constants/recipe_constants.dart';
import '../models/recipe_ingredient_input.dart';
import '../models/recipe_ingredient_model.dart';
import '../models/recipe_instruction_input.dart';
import '../models/recipe_model.dart';

class RecipeFormController extends ChangeNotifier {
  final RecipeModel? _originalRecipe;

  String _name = '';
  String _description = '';
  String _category = 'Breakfast';
  String _difficulty = 'Easy';
  String _prepTime = '';
  String _cookTime = '';

  int _servings = RecipeConstants.defaultServings;

  int _nextIngredientId = 0;
  int _nextInstructionId = 0;

  final List<RecipeIngredientInput> _ingredients = [];
  final List<RecipeInstructionInput> _instructions = [];

  bool _hasUnsavedChanges = false;

  RecipeFormController({RecipeModel? recipe}) : _originalRecipe = recipe {
    if (recipe != null) {
      if (!recipe.isPersonal) {
        throw ArgumentError('Only personal recipes can be edited.');
      }

      _initializeRecipe(recipe);
    }

    if (_ingredients.isEmpty) {
      _ingredients.add(RecipeIngredientInput(id: _nextIngredientId++));
    }

    if (_instructions.isEmpty) {
      _instructions.add(RecipeInstructionInput(id: _nextInstructionId++));
    }
  }

  bool get isEditMode => _originalRecipe != null;

  bool get hasUnsavedChanges => _hasUnsavedChanges;

  String get name => _name;

  String get description => _description;

  String get category => _category;

  String get difficulty => _difficulty;

  String get prepTime => _prepTime;

  String get cookTime => _cookTime;

  int get servings => _servings;

  List<RecipeIngredientInput> get ingredients =>
      List.unmodifiable(_ingredients);

  List<RecipeInstructionInput> get instructions =>
      List.unmodifiable(_instructions);

  bool get canRemoveIngredient => _ingredients.length > 1;

  bool get canRemoveInstruction => _instructions.length > 1;

  void _initializeRecipe(RecipeModel recipe) {
    _name = recipe.name;
    _description = recipe.description;
    _category = recipe.category;
    _difficulty = recipe.difficulty;
    _prepTime = recipe.prepTime.toString();
    _cookTime = recipe.cookTime.toString();
    _servings = recipe.servings;

    for (final ingredient in recipe.ingredients) {
      _ingredients.add(
        RecipeIngredientInput(
          id: _nextIngredientId++,
          name: ingredient.name,
          quantity: ingredient.quantity.toString(),
          unit: ingredient.unit,
        ),
      );
    }

    for (final instruction in recipe.instructions) {
      _instructions.add(
        RecipeInstructionInput(
          id: _nextInstructionId++,
          instruction: instruction,
        ),
      );
    }
  }

  void _notifyChange() {
    _hasUnsavedChanges = true;
    notifyListeners();
  }

  void markAsSaved() {
    if (!_hasUnsavedChanges) {
      return;
    }

    _hasUnsavedChanges = false;
    notifyListeners();
  }

  void updateName(String value) {
    if (_name == value) {
      return;
    }

    _name = value;
    _notifyChange();
  }

  void updateDescription(String value) {
    if (_description == value) {
      return;
    }

    _description = value;
    _notifyChange();
  }

  void updateCategory(String value) {
    if (!RecipeConstants.categories.contains(value) || _category == value) {
      return;
    }

    _category = value;
    _notifyChange();
  }

  void updateDifficulty(String value) {
    if (!RecipeConstants.difficulties.contains(value) || _difficulty == value) {
      return;
    }

    _difficulty = value;
    _notifyChange();
  }

  void updatePrepTime(String value) {
    if (_prepTime == value) {
      return;
    }

    _prepTime = value;
    _notifyChange();
  }

  void updateCookTime(String value) {
    if (_cookTime == value) {
      return;
    }

    _cookTime = value;
    _notifyChange();
  }

  void updateServings(int value) {
    if (value < RecipeConstants.minServings ||
        value > RecipeConstants.maxServings ||
        _servings == value) {
      return;
    }

    _servings = value;
    _notifyChange();
  }

  void addIngredient() {
    _ingredients.add(RecipeIngredientInput(id: _nextIngredientId++));

    _notifyChange();
  }

  void removeIngredient(int id) {
    if (!canRemoveIngredient) {
      return;
    }

    final index = _ingredients.indexWhere((ingredient) => ingredient.id == id);

    if (index == -1) {
      return;
    }

    _ingredients.removeAt(index);
    _notifyChange();
  }

  void updateIngredient(
    int id, {
    String? name,
    String? quantity,
    String? unit,
  }) {
    final index = _ingredients.indexWhere((ingredient) => ingredient.id == id);

    if (index == -1) {
      return;
    }

    if (unit != null && !RecipeConstants.units.contains(unit)) {
      return;
    }

    final current = _ingredients[index];

    final updated = current.copyWith(
      name: name,
      quantity: quantity,
      unit: unit,
    );

    if (current.name == updated.name &&
        current.quantity == updated.quantity &&
        current.unit == updated.unit) {
      return;
    }

    _ingredients[index] = updated;
    _notifyChange();
  }

  void addInstruction() {
    _instructions.add(RecipeInstructionInput(id: _nextInstructionId++));

    _notifyChange();
  }

  void removeInstruction(int id) {
    if (!canRemoveInstruction) {
      return;
    }

    final index = _instructions.indexWhere(
      (instruction) => instruction.id == id,
    );

    if (index == -1) {
      return;
    }

    _instructions.removeAt(index);
    _notifyChange();
  }

  void updateInstruction(int id, String value) {
    final index = _instructions.indexWhere(
      (instruction) => instruction.id == id,
    );

    if (index == -1 || _instructions[index].instruction == value) {
      return;
    }

    _instructions[index] = _instructions[index].copyWith(instruction: value);

    _notifyChange();
  }

  String? validateName(String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Please enter a recipe name.';
    }

    if (name.length > RecipeConstants.maxRecipeNameLength) {
      return 'Recipe name must not exceed 100 characters.';
    }

    return null;
  }

  String? validateDescription(String? value) {
    final description = value?.trim() ?? '';

    if (description.isEmpty) {
      return 'Please enter a description.';
    }

    if (description.length > RecipeConstants.maxDescriptionLength) {
      return 'Description must not exceed 500 characters.';
    }

    return null;
  }

  String? validateCategory(String? value) {
    if (value == null || !RecipeConstants.categories.contains(value)) {
      return 'Please select a valid category.';
    }

    return null;
  }

  String? validateDifficulty(String? value) {
    if (value == null || !RecipeConstants.difficulties.contains(value)) {
      return 'Please select a valid difficulty.';
    }

    return null;
  }

  String? validateTime(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Please enter a time.';
    }

    final time = int.tryParse(text);

    if (time == null || time < 0) {
      return 'Enter a non-negative whole number.';
    }

    return null;
  }

  String? validateIngredientName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter an ingredient name.';
    }

    return null;
  }

  String? validateIngredientQuantity(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Please enter a quantity.';
    }

    final quantity = double.tryParse(text);

    if (quantity == null || !quantity.isFinite || quantity <= 0) {
      return 'Enter a valid quantity greater than zero.';
    }

    return null;
  }

  String? validateIngredientUnit(String? value) {
    if (value == null || !RecipeConstants.units.contains(value)) {
      return 'Please select a valid unit.';
    }

    return null;
  }

  String? validateInstruction(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a cooking instruction.';
    }

    return null;
  }

  bool get isFormValid {
    if (validateName(_name) != null ||
        validateDescription(_description) != null ||
        validateCategory(_category) != null ||
        validateDifficulty(_difficulty) != null ||
        validateTime(_prepTime) != null ||
        validateTime(_cookTime) != null) {
      return false;
    }

    if (_servings < RecipeConstants.minServings ||
        _servings > RecipeConstants.maxServings) {
      return false;
    }

    if (_ingredients.isEmpty || _instructions.isEmpty) {
      return false;
    }

    for (final ingredient in _ingredients) {
      if (validateIngredientName(ingredient.name) != null ||
          validateIngredientQuantity(ingredient.quantity) != null ||
          validateIngredientUnit(ingredient.unit) != null) {
        return false;
      }
    }

    for (final instruction in _instructions) {
      if (validateInstruction(instruction.instruction) != null) {
        return false;
      }
    }

    return true;
  }

  String _normalizeIngredientName(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  RecipeModel? buildRecipe({
    required String recipeId,
    required String ownerId,
  }) {
    if (!isFormValid) {
      return null;
    }

    if (recipeId.trim().isEmpty || ownerId.trim().isEmpty) {
      return null;
    }

    final original = _originalRecipe;

    if (original != null &&
        (original.id != recipeId || original.ownerId != ownerId)) {
      return null;
    }

    final now = DateTime.now();

    return RecipeModel(
      id: original?.id ?? recipeId,
      name: _name.trim(),
      description: _description.trim(),
      category: _category,
      difficulty: _difficulty,
      prepTime: int.parse(_prepTime.trim()),
      cookTime: int.parse(_cookTime.trim()),
      servings: _servings,
      imagePath: original?.imagePath ?? '',
      source: 'personal',
      ownerId: ownerId,
      createdAt: original == null ? now : original.createdAt,
      updatedAt: now,
      version: original == null ? 1 : original.version + 1,
      ingredients: _ingredients.map((ingredient) {
        return RecipeIngredientModel(
          name: ingredient.name.trim(),
          normalizedName: _normalizeIngredientName(ingredient.name),
          quantity: double.parse(ingredient.quantity.trim()),
          unit: ingredient.unit,
        );
      }).toList(),
      instructions: _instructions
          .map((instruction) => instruction.instruction.trim())
          .toList(),
    );
  }
}
