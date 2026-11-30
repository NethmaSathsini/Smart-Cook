import 'package:flutter/foundation.dart';

import '../core/data/sample_recipes.dart';
import '../models/recipe_model.dart';

class RecipeCollectionController extends ChangeNotifier {
  final List<RecipeModel> _recipes = List.unmodifiable(
    SampleRecipes.featuredRecipes,
  );

  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedDifficulty = 'All';
  int? _maximumTime;

  List<RecipeModel> get recipes => _recipes;

  String get searchQuery => _searchQuery;

  String get selectedCategory => _selectedCategory;

  String get selectedDifficulty => _selectedDifficulty;

  int? get maximumTime => _maximumTime;

  List<String> get categories {
    final values = _recipes.map((recipe) => recipe.category).toSet().toList()
      ..sort();

    return ['All', ...values];
  }

  List<String> get difficulties => const ['All', 'Easy', 'Medium', 'Hard'];

  List<RecipeModel> get filteredRecipes {
    final query = _searchQuery.trim().toLowerCase();

    return _recipes
        .where((recipe) {
          final matchesSearch =
              query.isEmpty || recipe.name.toLowerCase().contains(query);

          final matchesCategory =
              _selectedCategory == 'All' ||
              recipe.category == _selectedCategory;

          final matchesDifficulty =
              _selectedDifficulty == 'All' ||
              recipe.difficulty == _selectedDifficulty;

          final matchesTime =
              _maximumTime == null || recipe.totalTime <= _maximumTime!;

          return matchesSearch &&
              matchesCategory &&
              matchesDifficulty &&
              matchesTime;
        })
        .toList(growable: false);
  }

  int get resultCount => filteredRecipes.length;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategory != 'All' ||
      _selectedDifficulty != 'All' ||
      _maximumTime != null;

  void updateSearchQuery(String value) {
    if (_searchQuery == value) return;

    _searchQuery = value;
    notifyListeners();
  }

  void updateCategory(String value) {
    if (!categories.contains(value)) return;
    if (_selectedCategory == value) return;

    _selectedCategory = value;
    notifyListeners();
  }

  void updateDifficulty(String value) {
    if (!difficulties.contains(value)) return;
    if (_selectedDifficulty == value) return;

    _selectedDifficulty = value;
    notifyListeners();
  }

  void updateMaximumTime(int? value) {
    if (value != null && value <= 0) return;
    if (_maximumTime == value) return;

    _maximumTime = value;
    notifyListeners();
  }

  void clearFilters() {
    if (!hasActiveFilters && _searchQuery.isEmpty) return;

    _searchQuery = '';
    _selectedCategory = 'All';
    _selectedDifficulty = 'All';
    _maximumTime = null;

    notifyListeners();
  }
}
