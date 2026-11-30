import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/controllers/recipe_collection_controller.dart';

void main() {
  late RecipeCollectionController controller;

  setUp(() {
    controller = RecipeCollectionController();
  });

  tearDown(() {
    controller.dispose();
  });

  group('Recipe Collection Controller Unit Tests', () {
    test('UT01.1 - Initial controller state', () {
      expect(controller.recipes.length, 2);
      expect(controller.resultCount, 2);
      expect(controller.searchQuery, '');
      expect(controller.selectedCategory, 'All');
      expect(controller.selectedDifficulty, 'All');
      expect(controller.maximumTime, isNull);
      expect(controller.hasActiveFilters, isFalse);
    });

    test('UT01.2 - Available categories', () {
      expect(controller.categories, ['All', 'Dinner', 'Lunch']);
    });

    test('UT01.3 - Available difficulties', () {
      expect(controller.difficulties, ['All', 'Easy', 'Medium', 'Hard']);
    });

    test('UT01.4 - Search by recipe name', () {
      controller.updateSearchQuery('Rice');

      expect(controller.resultCount, 1);
      expect(controller.filteredRecipes.single.name, 'Vegetable Fried Rice');
    });

    test('UT01.5 - Partial recipe name search', () {
      controller.updateSearchQuery('Past');

      expect(controller.resultCount, 1);
      expect(controller.filteredRecipes.single.name, 'Vegetable Pasta');
    });

    test('UT01.6 - Search matching multiple recipes', () {
      controller.updateSearchQuery('Vegetable');

      expect(controller.resultCount, 2);
    });

    test('UT01.7 - Case-insensitive search', () {
      controller.updateSearchQuery('RICE');

      expect(controller.resultCount, 1);
      expect(controller.filteredRecipes.single.name, 'Vegetable Fried Rice');
    });

    test('UT01.8 - Search with surrounding whitespace', () {
      controller.updateSearchQuery(' Rice ');

      expect(controller.resultCount, 1);
    });

    test('UT01.9 - Whitespace-only search', () {
      controller.updateSearchQuery('   ');

      expect(controller.resultCount, 2);
      expect(controller.hasActiveFilters, isFalse);
    });

    test('UT01.10 - Search without matching recipes', () {
      controller.updateSearchQuery('Pizza');

      expect(controller.filteredRecipes, isEmpty);
      expect(controller.resultCount, 0);
    });

    test('UT01.11 - Search with special characters', () {
      controller.updateSearchQuery(r'@#$');

      expect(controller.resultCount, 0);
    });

    test('UT01.12 - Clear search query', () {
      controller.updateSearchQuery('Rice');
      controller.updateSearchQuery('');

      expect(controller.searchQuery, '');
      expect(controller.resultCount, 2);
    });

    test('UT01.13 - Lunch category filter', () {
      controller.updateCategory('Lunch');

      expect(controller.resultCount, 1);
      expect(controller.filteredRecipes.single.name, 'Vegetable Fried Rice');
    });

    test('UT01.14 - Dinner category filter', () {
      controller.updateCategory('Dinner');

      expect(controller.resultCount, 1);
      expect(controller.filteredRecipes.single.name, 'Vegetable Pasta');
    });

    test('UT01.15 - Reset category filter', () {
      controller.updateCategory('Lunch');
      controller.updateCategory('All');

      expect(controller.resultCount, 2);
    });

    test('UT01.16 - Invalid category is ignored', () {
      controller.updateCategory('Lunch');
      controller.updateCategory('Invalid Category');

      expect(controller.selectedCategory, 'Lunch');
      expect(controller.resultCount, 1);
    });

    test('UT01.17 - Easy difficulty filter', () {
      controller.updateDifficulty('Easy');

      expect(controller.resultCount, 2);
    });

    test('UT01.18 - Medium difficulty filter', () {
      controller.updateDifficulty('Medium');

      expect(controller.resultCount, 0);
    });

    test('UT01.19 - Hard difficulty filter', () {
      controller.updateDifficulty('Hard');

      expect(controller.resultCount, 0);
    });

    test('UT01.20 - Invalid difficulty is ignored', () {
      controller.updateDifficulty('Easy');
      controller.updateDifficulty('Invalid Difficulty');

      expect(controller.selectedDifficulty, 'Easy');
    });

    test('UT01.21 - Maximum time of 15 minutes', () {
      controller.updateMaximumTime(15);

      expect(controller.resultCount, 0);
    });

    test('UT01.22 - Maximum time of 30 minutes', () {
      controller.updateMaximumTime(30);

      expect(controller.resultCount, 2);
    });

    test('UT01.23 - Maximum time boundary', () {
      controller.updateMaximumTime(25);

      expect(controller.resultCount, 1);
      expect(controller.filteredRecipes.single.name, 'Vegetable Fried Rice');
    });

    test('UT01.24 - Maximum time of 60 minutes', () {
      controller.updateMaximumTime(60);

      expect(controller.resultCount, 2);
    });

    test('UT01.25 - Invalid maximum time is ignored', () {
      controller.updateMaximumTime(30);
      controller.updateMaximumTime(0);
      controller.updateMaximumTime(-10);

      expect(controller.maximumTime, 30);
    });

    test('UT01.26 - Reset maximum time', () {
      controller.updateMaximumTime(15);
      controller.updateMaximumTime(null);

      expect(controller.maximumTime, isNull);
      expect(controller.resultCount, 2);
    });

    test('UT01.27 - Combined matching filters', () {
      controller.updateCategory('Lunch');
      controller.updateDifficulty('Easy');
      controller.updateMaximumTime(30);

      expect(controller.resultCount, 1);
      expect(controller.filteredRecipes.single.name, 'Vegetable Fried Rice');
    });

    test('UT01.28 - Combined conflicting filters', () {
      controller.updateCategory('Dinner');
      controller.updateDifficulty('Hard');

      expect(controller.resultCount, 0);
    });

    test('UT01.29 - Search with matching category', () {
      controller.updateSearchQuery('Rice');
      controller.updateCategory('Lunch');

      expect(controller.resultCount, 1);
    });

    test('UT01.30 - Search with conflicting category', () {
      controller.updateSearchQuery('Rice');
      controller.updateCategory('Dinner');

      expect(controller.resultCount, 0);
    });

    test('UT01.31 - Clear search preserves category', () {
      controller.updateCategory('Lunch');
      controller.updateSearchQuery('Rice');
      controller.updateSearchQuery('');

      expect(controller.searchQuery, '');
      expect(controller.selectedCategory, 'Lunch');
      expect(controller.resultCount, 1);
    });

    test('UT01.32 - Clear all filters', () {
      controller.updateSearchQuery('Rice');
      controller.updateCategory('Lunch');
      controller.updateDifficulty('Easy');
      controller.updateMaximumTime(30);

      controller.clearFilters();

      expect(controller.searchQuery, '');
      expect(controller.selectedCategory, 'All');
      expect(controller.selectedDifficulty, 'All');
      expect(controller.maximumTime, isNull);
      expect(controller.hasActiveFilters, isFalse);
      expect(controller.resultCount, 2);
    });

    test('UT01.33 - Active filter detection', () {
      expect(controller.hasActiveFilters, isFalse);

      controller.updateCategory('Lunch');

      expect(controller.hasActiveFilters, isTrue);

      controller.clearFilters();

      expect(controller.hasActiveFilters, isFalse);
    });

    test('UT01.34 - State changes notify listeners', () {
      var notificationCount = 0;

      controller.addListener(() {
        notificationCount++;
      });

      controller.updateSearchQuery('Rice');
      controller.updateCategory('Lunch');
      controller.updateDifficulty('Easy');
      controller.updateMaximumTime(30);
      controller.clearFilters();

      expect(notificationCount, 5);
    });

    test('UT01.35 - Unchanged state does not notify listeners', () {
      var notificationCount = 0;

      controller.addListener(() {
        notificationCount++;
      });

      controller.updateSearchQuery('');
      controller.updateCategory('All');
      controller.updateDifficulty('All');
      controller.updateMaximumTime(null);
      controller.clearFilters();

      expect(notificationCount, 0);
    });

    test('UT01.36 - Invalid values do not notify listeners', () {
      var notificationCount = 0;

      controller.addListener(() {
        notificationCount++;
      });

      controller.updateCategory('Invalid');
      controller.updateDifficulty('Invalid');
      controller.updateMaximumTime(0);
      controller.updateMaximumTime(-5);

      expect(notificationCount, 0);
    });

    test('UT01.37 - Original recipe list remains unchanged', () {
      controller.updateSearchQuery('Rice');

      expect(controller.filteredRecipes.length, 1);
      expect(controller.recipes.length, 2);

      controller.clearFilters();

      expect(controller.filteredRecipes.length, 2);
    });

    test('UT01.38 - Original recipe list is unmodifiable', () {
      expect(() => controller.recipes.clear(), throwsUnsupportedError);

      expect(controller.recipes.length, 2);
    });

    test('UT01.39 - Clear whitespace-only search query', () {
      controller.updateSearchQuery('   ');

      expect(controller.hasActiveFilters, isFalse);

      controller.clearFilters();

      expect(controller.searchQuery, '');
      expect(controller.resultCount, 2);
      expect(controller.hasActiveFilters, isFalse);
    });
  });
}
