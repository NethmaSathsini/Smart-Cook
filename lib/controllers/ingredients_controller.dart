import 'package:flutter/foundation.dart';

import '../core/constants/recipe_constants.dart';
import '../models/ingredient_model.dart';

class IngredientsController extends ChangeNotifier {
  final List<IngredientModel> _ingredients = [];

  String _searchQuery = '';

  static const int maxIngredientNameLength = 100;

  IngredientsController({List<IngredientModel> initialIngredients = const []}) {
    for (final ingredient in initialIngredients) {
      if (!_isValidIngredient(ingredient) ||
          getIngredientById(ingredient.id) != null ||
          isDuplicateName(ingredient.name)) {
        throw ArgumentError('Invalid or duplicate initial ingredient.');
      }

      _ingredients.add(ingredient);
    }
  }

  List<IngredientModel> get ingredients => List.unmodifiable(_ingredients);

  String get searchQuery => _searchQuery;

  int get ingredientCount => _ingredients.length;

  bool get hasIngredients => _ingredients.isNotEmpty;

  bool get hasActiveSearch => _searchQuery.trim().isNotEmpty;

  List<IngredientModel> get filteredIngredients {
    final query = IngredientModel.normalizeName(_searchQuery);

    if (query.isEmpty) {
      return List.unmodifiable(_ingredients);
    }

    return List.unmodifiable(
      _ingredients.where(
        (ingredient) => ingredient.normalizedName.contains(query),
      ),
    );
  }

  int get resultCount => filteredIngredients.length;

  Set<String> get availableIngredientNames => Set.unmodifiable(
    _ingredients.map((ingredient) => ingredient.normalizedName),
  );

  void updateSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }

    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    if (_searchQuery.isEmpty) {
      return;
    }

    _searchQuery = '';
    notifyListeners();
  }

  IngredientModel? getIngredientById(String id) {
    for (final ingredient in _ingredients) {
      if (ingredient.id == id) {
        return ingredient;
      }
    }

    return null;
  }

  bool isDuplicateName(String name, {String? excludeId}) {
    final normalizedName = IngredientModel.normalizeName(name);

    return _ingredients.any(
      (ingredient) =>
          ingredient.id != excludeId &&
          ingredient.normalizedName == normalizedName,
    );
  }

  String? validateName(String? value, {String? excludeId}) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Please enter an ingredient name.';
    }

    if (name.length > maxIngredientNameLength) {
      return 'Ingredient name cannot exceed 100 characters.';
    }

    if (isDuplicateName(name, excludeId: excludeId)) {
      return 'This ingredient already exists.';
    }

    return null;
  }

  String? validateQuantity(String? value) {
    final quantity = double.tryParse(value?.trim() ?? '');

    if (quantity == null || !quantity.isFinite || quantity <= 0) {
      return 'Enter a valid quantity greater than zero.';
    }

    return null;
  }

  String? validateUnit(String? value) {
    if (value == null || !RecipeConstants.units.contains(value)) {
      return 'Please select a valid unit.';
    }

    return null;
  }

  bool _isValidIngredient(IngredientModel ingredient, {String? excludeId}) {
    return ingredient.id.trim().isNotEmpty &&
        validateName(ingredient.name, excludeId: excludeId) == null &&
        validateQuantity(ingredient.quantity.toString()) == null &&
        validateUnit(ingredient.unit) == null &&
        ingredient.normalizedName ==
            IngredientModel.normalizeName(ingredient.name) &&
        ingredient.version >= 1;
  }

  bool addIngredient({
    required String id,
    required String name,
    required double quantity,
    required String unit,
  }) {
    if (getIngredientById(id) != null) {
      return false;
    }

    final now = DateTime.now();

    final ingredient = IngredientModel(
      id: id,
      name: name.trim().replaceAll(RegExp(r'\s+'), ' '),
      normalizedName: IngredientModel.normalizeName(name),
      quantity: quantity,
      unit: unit,
      createdAt: now,
      updatedAt: now,
      version: 1,
    );

    if (!_isValidIngredient(ingredient)) {
      return false;
    }

    _ingredients.add(ingredient);
    notifyListeners();

    return true;
  }

  bool updateIngredient({
    required String id,
    required String name,
    required double quantity,
    required String unit,
  }) {
    final index = _ingredients.indexWhere((ingredient) => ingredient.id == id);

    if (index == -1) {
      return false;
    }

    final original = _ingredients[index];

    final updated = original.copyWith(
      name: name.trim().replaceAll(RegExp(r'\s+'), ' '),
      normalizedName: IngredientModel.normalizeName(name),
      quantity: quantity,
      unit: unit,
      updatedAt: DateTime.now(),
      version: original.version + 1,
    );

    if (!_isValidIngredient(updated, excludeId: id)) {
      return false;
    }

    _ingredients[index] = updated;
    notifyListeners();

    return true;
  }

  bool deleteIngredient(String id) {
    final index = _ingredients.indexWhere((ingredient) => ingredient.id == id);

    if (index == -1) {
      return false;
    }

    _ingredients.removeAt(index);
    notifyListeners();

    return true;
  }
}
