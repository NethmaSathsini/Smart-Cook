import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/data/sample_recipes.dart';
import '../models/recipe_model.dart';
import '../services/recipe_service.dart';

class RecipeCollectionController extends ChangeNotifier {
  final RecipeService? _recipeService;

  StreamSubscription<List<RecipeModel>>? _subscription;

  List<RecipeModel> _recipes = [];

  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedDifficulty = 'All';
  int? _maximumTime;

  bool _isLoading = false;
  bool _isDisposed = false;
  String? _errorMessage;

  int _subscriptionVersion = 0;

  RecipeCollectionController({
    RecipeService? recipeService,
    List<RecipeModel>? initialRecipes,
  }) : _recipeService = recipeService {
    _recipes = List.unmodifiable(
      initialRecipes ??
          (recipeService == null
              ? SampleRecipes.featuredRecipes
              : <RecipeModel>[]),
    );

    if (_recipeService != null) {
      loadRecipes();
    }
  }
  RecipeService? get recipeService => _recipeService;

  List<RecipeModel> get recipes => _recipes;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  bool get hasError => _errorMessage != null;

  bool get hasRecipes => _recipes.isNotEmpty;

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

  Future<void> loadRecipes() async {
    final service = _recipeService;

    if (service == null || _isDisposed) return;

    final version = ++_subscriptionVersion;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _subscription?.cancel();

      if (_isDisposed || version != _subscriptionVersion) {
        return;
      }

      _subscription = service.watchDefaultRecipes().listen(
        (recipes) {
          if (_isDisposed || version != _subscriptionVersion) {
            return;
          }

          _recipes = List.unmodifiable(recipes);

          if (!categories.contains(_selectedCategory)) {
            _selectedCategory = 'All';
          }

          _isLoading = false;
          _errorMessage = null;

          notifyListeners();
        },
        onError: (Object error) {
          if (_isDisposed || version != _subscriptionVersion) {
            return;
          }

          _isLoading = false;
          _errorMessage = 'Unable to load recipes. Please try again.';

          notifyListeners();
        },
      );
    } catch (_) {
      if (_isDisposed || version != _subscriptionVersion) {
        return;
      }

      _isLoading = false;
      _errorMessage = 'Unable to load recipes. Please try again.';

      notifyListeners();
    }
  }

  Future<void> retry() => loadRecipes();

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

  @override
  void dispose() {
    _isDisposed = true;
    _subscriptionVersion++;
    _subscription?.cancel();
    super.dispose();
  }
}
