import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_cook/controllers/my_recipes_controller.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/models/recipe_ingredient_model.dart';
import 'package:smart_cook/models/recipe_model.dart';
import 'package:smart_cook/views/recipes/my_recipes_screen.dart';
import 'package:smart_cook/views/recipes/recipe_details_screen.dart';
import 'package:smart_cook/widgets/common/empty_state.dart';
import 'package:smart_cook/widgets/recipe/personal_recipe_card.dart';
import 'package:smart_cook/widgets/recipe/recipe_search_bar.dart';
import 'package:smart_cook/views/recipes/add_edit_recipe_screen.dart';

RecipeModel createRecipe({
  String id = 'personal_001',
  String name = 'Homemade Pancakes',
  String difficulty = 'Easy',
  int servings = 2,
}) {
  return RecipeModel(
    id: id,
    name: name,
    description: 'A simple homemade recipe.',
    category: 'Breakfast',
    difficulty: difficulty,
    prepTime: 10,
    cookTime: 15,
    servings: servings,
    imagePath: '',
    source: 'personal',
    ownerId: 'test_user',
    ingredients: const [
      RecipeIngredientModel(
        name: 'Flour',
        normalizedName: 'flour',
        quantity: 1,
        unit: 'cup',
      ),
    ],
    instructions: const ['Prepare the ingredients.', 'Cook and serve.'],
  );
}

List<RecipeModel> createSampleRecipes() {
  return [
    createRecipe(),
    createRecipe(
      id: 'personal_002',
      name: 'Chicken Fried Rice',
      difficulty: 'Medium',
      servings: 4,
    ),
  ];
}

Future<MyRecipesController> pumpMyRecipesScreen(
  WidgetTester tester, {
  List<RecipeModel>? recipes,
  String initialSearch = '',
  Size screenSize = const Size(430, 932),
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = screenSize;

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final controller = MyRecipesController(
    initialRecipes: recipes ?? createSampleRecipes(),
  );

  controller.updateSearchQuery(initialSearch);

  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: controller,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          );
        },
        home: const MyRecipesScreen(),
      ),
    ),
  );

  await tester.pumpAndSettle();

  return controller;
}

Future<void> enterSearch(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(TextField), query);

  await tester.pumpAndSettle();
}

Finder recipeCard(String id) {
  return find.byWidgetPredicate(
    (widget) => widget is PersonalRecipeCard && widget.recipe.id == id,
  );
}

Finder recipeAction(String id, String action) {
  return find.descendant(of: recipeCard(id), matching: find.text(action));
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> openDeleteDialog(WidgetTester tester, String id) async {
  await tapVisible(tester, recipeAction(id, 'Delete'));
}

Future<void> confirmDeletion(WidgetTester tester) async {
  final deleteButton = find.descendant(
    of: find.byType(AlertDialog),
    matching: find.text('Delete'),
  );

  await tester.tap(deleteButton);
  await tester.pumpAndSettle();
}

Future<void> enterRecipeField(
  WidgetTester tester,
  String label,
  String value,
) async {
  final field = find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.labelText == label,
  );

  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

Future<void> fillNewRecipeForm(
  WidgetTester tester, {
  String name = 'Vegetable Soup',
}) async {
  await enterRecipeField(tester, 'Recipe Name', name);
  await enterRecipeField(
    tester,
    'Description',
    'A simple homemade vegetable soup.',
  );
  await enterRecipeField(tester, 'Prep Time (min)', '10');
  await enterRecipeField(tester, 'Cook Time (min)', '20');
  await enterRecipeField(tester, 'Ingredient Name', 'Carrot');
  await enterRecipeField(tester, 'Quantity', '200');
  await enterRecipeField(
    tester,
    'Cooking Instruction',
    'Cook the vegetables until soft.',
  );
}

void main() {
  group('My Recipes Screen - Initial Display', () {
    testWidgets('WT20.1 - Screen title is displayed', (tester) async {
      await pumpMyRecipesScreen(tester);

      expect(find.text('My Recipes'), findsOneWidget);
    });

    testWidgets('WT20.2 - Screen description is displayed', (tester) async {
      await pumpMyRecipesScreen(tester);

      expect(find.text('Create and manage your own recipes.'), findsOneWidget);
    });

    testWidgets('WT20.3 - Add New Recipe button is displayed', (tester) async {
      await pumpMyRecipesScreen(tester);

      expect(find.text('Add New Recipe'), findsOneWidget);
    });

    testWidgets('WT20.4 - Personal recipes are displayed', (tester) async {
      await pumpMyRecipesScreen(tester);

      expect(find.byType(PersonalRecipeCard), findsNWidgets(2));
      expect(find.text('Homemade Pancakes'), findsOneWidget);
      expect(find.text('Chicken Fried Rice'), findsOneWidget);
    });

    testWidgets('WT20.5 - Initial recipe count is correct', (tester) async {
      await pumpMyRecipesScreen(tester);

      expect(find.text('2 recipes found'), findsOneWidget);
    });

    testWidgets('WT20.6 - Search bar is displayed', (tester) async {
      await pumpMyRecipesScreen(tester);

      expect(find.byType(RecipeSearchBar), findsOneWidget);
    });

    testWidgets('WT20.7 - Empty state is hidden with recipes', (tester) async {
      await pumpMyRecipesScreen(tester);

      expect(find.text('No Recipes Yet'), findsNothing);
    });
  });

  group('My Recipes Screen - Empty Collection', () {
    testWidgets('WT20.8 - Empty collection message is displayed', (
      tester,
    ) async {
      await pumpMyRecipesScreen(tester, recipes: []);

      expect(find.text('No Recipes Yet'), findsOneWidget);
      expect(find.byType(EmptyState), findsOneWidget);
    });

    testWidgets('WT20.9 - Empty collection has no recipe cards', (
      tester,
    ) async {
      await pumpMyRecipesScreen(tester, recipes: []);

      expect(find.byType(PersonalRecipeCard), findsNothing);
    });

    testWidgets('WT20.10 - Empty collection hides search bar', (tester) async {
      await pumpMyRecipesScreen(tester, recipes: []);

      expect(find.byType(RecipeSearchBar), findsNothing);
    });

    testWidgets('WT20.11 - Empty collection action is displayed', (
      tester,
    ) async {
      await pumpMyRecipesScreen(tester, recipes: []);

      expect(find.text('Add Your First Recipe'), findsOneWidget);
    });

    testWidgets('WT20.12 - Empty collection action opens Add Recipe', (
      tester,
    ) async {
      await pumpMyRecipesScreen(tester, recipes: []);

      await tapVisible(tester, find.text('Add Your First Recipe'));

      expect(find.byType(AddEditRecipeScreen), findsOneWidget);
      expect(find.text('Add Recipe'), findsOneWidget);
      expect(find.text('Save Recipe'), findsOneWidget);
    });
  });

  group('My Recipes Screen - Search Functionality', () {
    testWidgets('WT20.13 - Search filters personal recipes', (tester) async {
      await pumpMyRecipesScreen(tester);

      await enterSearch(tester, 'pancakes');

      expect(find.text('Homemade Pancakes'), findsOneWidget);
      expect(find.text('Chicken Fried Rice'), findsNothing);
    });

    testWidgets('WT20.14 - Search supports partial names', (tester) async {
      await pumpMyRecipesScreen(tester);

      await enterSearch(tester, 'rice');

      expect(find.text('Chicken Fried Rice'), findsOneWidget);
      expect(find.text('Homemade Pancakes'), findsNothing);
    });

    testWidgets('WT20.15 - Search is case-insensitive', (tester) async {
      await pumpMyRecipesScreen(tester);

      await enterSearch(tester, 'PANCAKES');

      expect(find.text('Homemade Pancakes'), findsOneWidget);
      expect(find.byType(PersonalRecipeCard), findsOneWidget);
    });

    testWidgets('WT20.16 - Search ignores surrounding spaces', (tester) async {
      await pumpMyRecipesScreen(tester);

      await enterSearch(tester, '  rice  ');

      expect(find.text('Chicken Fried Rice'), findsOneWidget);
      expect(find.byType(PersonalRecipeCard), findsOneWidget);
    });

    testWidgets('WT20.17 - Search updates the result count', (tester) async {
      await pumpMyRecipesScreen(tester);

      await enterSearch(tester, 'rice');

      expect(find.text('1 recipe found'), findsOneWidget);
    });

    testWidgets('WT20.18 - No matching recipes shows empty search', (
      tester,
    ) async {
      await pumpMyRecipesScreen(tester);

      await enterSearch(tester, 'pizza');

      expect(find.text('No Recipes Found'), findsOneWidget);
      expect(find.text('0 recipes found'), findsOneWidget);
      expect(find.byType(PersonalRecipeCard), findsNothing);
    });

    testWidgets('WT20.19 - Clear search restores all recipes', (tester) async {
      final controller = await pumpMyRecipesScreen(tester);

      await enterSearch(tester, 'rice');

      await tapVisible(tester, find.byTooltip('Clear search'));

      expect(controller.searchQuery, isEmpty);
      expect(find.byType(PersonalRecipeCard), findsNWidgets(2));
      expect(find.text('2 recipes found'), findsOneWidget);
    });

    testWidgets('WT20.20 - Empty search action restores recipes', (
      tester,
    ) async {
      final controller = await pumpMyRecipesScreen(tester);

      await enterSearch(tester, 'pizza');

      await tapVisible(tester, find.text('Clear search'));

      expect(controller.searchQuery, isEmpty);
      expect(find.text('No Recipes Found'), findsNothing);
      expect(find.byType(PersonalRecipeCard), findsNWidgets(2));
    });

    testWidgets('WT20.21 - Search updates controller state', (tester) async {
      final controller = await pumpMyRecipesScreen(tester);

      await enterSearch(tester, 'rice');

      expect(controller.searchQuery, 'rice');
      expect(controller.resultCount, 1);
      expect(controller.recipeCount, 2);
    });

    testWidgets('WT20.22 - Existing search state is restored', (tester) async {
      await pumpMyRecipesScreen(tester, initialSearch: 'rice');

      final field = tester.widget<TextField>(find.byType(TextField));

      expect(field.controller?.text, 'rice');
      expect(find.text('Chicken Fried Rice'), findsOneWidget);
      expect(find.byType(PersonalRecipeCard), findsOneWidget);
    });
  });

  group('My Recipes Screen - Recipe Actions', () {
    testWidgets('WT20.23 - Add button opens Add Recipe screen', (tester) async {
      await pumpMyRecipesScreen(tester);

      await tapVisible(tester, find.text('Add New Recipe'));

      expect(find.byType(AddEditRecipeScreen), findsOneWidget);
      expect(find.text('Add Recipe'), findsOneWidget);
      expect(find.text('Save Recipe'), findsOneWidget);
    });

    testWidgets('WT20.24 - View opens recipe details', (tester) async {
      await pumpMyRecipesScreen(tester);

      await tapVisible(tester, recipeAction('personal_001', 'View'));

      expect(find.byType(RecipeDetailsScreen), findsOneWidget);

      expect(find.text('Recipe Details'), findsOneWidget);
    });

    testWidgets('WT20.25 - View opens the correct recipe', (tester) async {
      await pumpMyRecipesScreen(tester);

      await tapVisible(tester, recipeAction('personal_002', 'View'));

      final details = tester.widget<RecipeDetailsScreen>(
        find.byType(RecipeDetailsScreen),
      );

      expect(details.recipe.id, 'personal_002');
      expect(details.recipe.name, 'Chicken Fried Rice');
    });

    testWidgets('WT20.26 - Back navigation restores My Recipes', (
      tester,
    ) async {
      await pumpMyRecipesScreen(tester);

      await tapVisible(tester, recipeAction('personal_001', 'View'));

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(MyRecipesScreen), findsOneWidget);
      expect(find.byType(PersonalRecipeCard), findsNWidgets(2));
    });

    testWidgets('WT20.27 - Edit opens the correct recipe', (tester) async {
      await pumpMyRecipesScreen(tester);

      await tapVisible(tester, recipeAction('personal_001', 'Edit'));

      expect(find.byType(AddEditRecipeScreen), findsOneWidget);
      expect(find.text('Edit Recipe'), findsOneWidget);
      expect(find.text('Update Recipe'), findsOneWidget);

      final screen = tester.widget<AddEditRecipeScreen>(
        find.byType(AddEditRecipeScreen),
      );

      expect(screen.recipe?.id, 'personal_001');
      expect(screen.recipe?.name, 'Homemade Pancakes');
      expect(screen.ownerId, 'test_user');
    });
  });

  group('My Recipes Screen - Delete Functionality', () {
    testWidgets('WT20.28 - Delete opens confirmation dialog', (tester) async {
      await pumpMyRecipesScreen(tester);

      await openDeleteDialog(tester, 'personal_001');

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Delete Recipe'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('WT20.29 - Dialog contains correct recipe name', (
      tester,
    ) async {
      await pumpMyRecipesScreen(tester);

      await openDeleteDialog(tester, 'personal_001');

      expect(
        find.text(
          'Are you sure you want to delete "Homemade Pancakes"? '
          'This action cannot be undone.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('WT20.30 - Cancel keeps the recipe', (tester) async {
      final controller = await pumpMyRecipesScreen(tester);

      await openDeleteDialog(tester, 'personal_001');

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(controller.recipeCount, 2);
      expect(find.byType(PersonalRecipeCard), findsNWidgets(2));
    });

    testWidgets('WT20.31 - Confirm removes selected recipe', (tester) async {
      final controller = await pumpMyRecipesScreen(tester);

      await openDeleteDialog(tester, 'personal_001');
      await confirmDeletion(tester);

      expect(controller.getRecipeById('personal_001'), isNull);

      expect(find.text('Homemade Pancakes'), findsNothing);
      expect(find.text('Chicken Fried Rice'), findsOneWidget);
    });

    testWidgets('WT20.32 - Deletion updates recipe count', (tester) async {
      final controller = await pumpMyRecipesScreen(tester);

      await openDeleteDialog(tester, 'personal_001');
      await confirmDeletion(tester);

      expect(controller.recipeCount, 1);
      expect(find.text('1 recipe found'), findsOneWidget);
    });

    testWidgets('WT20.33 - Successful deletion shows feedback', (tester) async {
      await pumpMyRecipesScreen(tester);

      await openDeleteDialog(tester, 'personal_001');
      await confirmDeletion(tester);

      expect(find.text('Recipe deleted successfully.'), findsOneWidget);
    });

    testWidgets('WT20.34 - Deleting final recipe shows empty state', (
      tester,
    ) async {
      final controller = await pumpMyRecipesScreen(
        tester,
        recipes: [createRecipe()],
      );

      await openDeleteDialog(tester, 'personal_001');
      await confirmDeletion(tester);

      expect(controller.recipes, isEmpty);
      expect(find.text('No Recipes Yet'), findsOneWidget);
      expect(find.byType(PersonalRecipeCard), findsNothing);
    });

    testWidgets('WT20.35 - Deletion updates active search results', (
      tester,
    ) async {
      final controller = await pumpMyRecipesScreen(tester);

      await enterSearch(tester, 'pancakes');

      await openDeleteDialog(tester, 'personal_001');
      await confirmDeletion(tester);

      expect(controller.recipeCount, 1);
      expect(controller.resultCount, 0);
      expect(find.text('No Recipes Found'), findsOneWidget);
    });
  });

  group('My Recipes Screen - Controller Integration', () {
    testWidgets('WT20.36 - Controller addition updates screen', (tester) async {
      final controller = await pumpMyRecipesScreen(tester);

      controller.addRecipe(
        createRecipe(id: 'personal_003', name: 'Vegetable Soup'),
      );

      await tester.pumpAndSettle();

      expect(find.text('Vegetable Soup'), findsOneWidget);
      expect(find.text('3 recipes found'), findsOneWidget);
    });

    testWidgets('WT20.37 - Controller update refreshes recipe card', (
      tester,
    ) async {
      final controller = await pumpMyRecipesScreen(tester);

      controller.updateRecipe(createRecipe(name: 'Banana Pancakes'));

      await tester.pumpAndSettle();

      expect(find.text('Banana Pancakes'), findsOneWidget);
      expect(find.text('Homemade Pancakes'), findsNothing);
    });

    testWidgets('WT20.38 - First addition replaces empty state', (
      tester,
    ) async {
      final controller = await pumpMyRecipesScreen(tester, recipes: []);

      controller.addRecipe(createRecipe());

      await tester.pumpAndSettle();

      expect(find.text('No Recipes Yet'), findsNothing);
      expect(find.text('Homemade Pancakes'), findsOneWidget);
      expect(find.text('1 recipe found'), findsOneWidget);
    });
  });

  group('My Recipes Screen - Responsive Layout', () {
    testWidgets('WT20.39 - Small screen has no overflow', (tester) async {
      await pumpMyRecipesScreen(tester, screenSize: const Size(320, 568));

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT20.40 - Standard mobile screen has no overflow', (
      tester,
    ) async {
      await pumpMyRecipesScreen(tester, screenSize: const Size(360, 800));

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT20.41 - Tablet screen has no overflow', (tester) async {
      await pumpMyRecipesScreen(tester, screenSize: const Size(800, 1024));

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT20.42 - Landscape screen has no overflow', (tester) async {
      await pumpMyRecipesScreen(tester, screenSize: const Size(800, 360));

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT20.43 - Increased text size has no overflow', (
      tester,
    ) async {
      await pumpMyRecipesScreen(
        tester,
        screenSize: const Size(360, 800),
        textScale: 1.5,
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT20.44 - Large text size has no overflow', (tester) async {
      await pumpMyRecipesScreen(
        tester,
        screenSize: const Size(360, 800),
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('WT20.45 - Empty state supports small screens', (tester) async {
      await pumpMyRecipesScreen(
        tester,
        recipes: [],
        screenSize: const Size(320, 568),
      );

      expect(find.text('No Recipes Yet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('My Recipes Screen - Add Edit Integration', () {
    testWidgets('WT20.46 - Saving first recipe updates empty collection', (
      tester,
    ) async {
      final controller = await pumpMyRecipesScreen(tester, recipes: []);

      await tapVisible(tester, find.text('Add Your First Recipe'));
      await fillNewRecipeForm(tester);
      await tapVisible(tester, find.text('Save Recipe'));

      expect(find.byType(AddEditRecipeScreen), findsNothing);
      expect(find.byType(MyRecipesScreen), findsOneWidget);
      expect(controller.recipeCount, 1);
      expect(controller.recipes.first.name, 'Vegetable Soup');
      expect(controller.recipes.first.source, 'personal');
      expect(controller.recipes.first.ownerId, 'test_user');
      expect(controller.recipes.first.ingredients.first.name, 'Carrot');
      expect(controller.recipes.first.ingredients.first.quantity, 200.0);
      expect(find.text('Vegetable Soup'), findsOneWidget);
      expect(find.text('1 recipe found'), findsOneWidget);
      expect(find.text('No Recipes Yet'), findsNothing);
      expect(find.text('Recipe added successfully.'), findsOneWidget);
    });

    testWidgets('WT20.47 - Adding recipe preserves existing recipes', (
      tester,
    ) async {
      final controller = await pumpMyRecipesScreen(tester);

      await tapVisible(tester, find.text('Add New Recipe'));
      await fillNewRecipeForm(tester);
      await tapVisible(tester, find.text('Save Recipe'));

      expect(controller.recipeCount, 3);
      expect(controller.getRecipeById('personal_001'), isNotNull);
      expect(controller.getRecipeById('personal_002'), isNotNull);
      expect(find.text('Vegetable Soup'), findsOneWidget);
      expect(find.text('3 recipes found'), findsOneWidget);

      final ids = controller.recipes.map((recipe) => recipe.id).toSet();

      expect(ids.length, 3);
    });

    testWidgets('WT20.48 - Updating recipe preserves identity', (tester) async {
      final controller = await pumpMyRecipesScreen(tester);
      final original = controller.getRecipeById('personal_001')!;

      await tapVisible(tester, recipeAction('personal_001', 'Edit'));

      await enterRecipeField(tester, 'Recipe Name', 'Banana Pancakes');

      await tapVisible(tester, find.text('Update Recipe'));

      final updated = controller.getRecipeById('personal_001')!;

      expect(controller.recipeCount, 2);
      expect(updated.name, 'Banana Pancakes');
      expect(updated.id, original.id);
      expect(updated.ownerId, original.ownerId);
      expect(updated.version, original.version + 1);
      expect(updated.ingredients.first.name, 'Flour');
      expect(find.text('Banana Pancakes'), findsOneWidget);
      expect(find.text('Homemade Pancakes'), findsNothing);
      expect(find.text('Recipe updated successfully.'), findsOneWidget);
    });

    testWidgets('WT20.49 - Successful addition clears active search', (
      tester,
    ) async {
      final controller = await pumpMyRecipesScreen(tester);

      await enterSearch(tester, 'pancakes');

      expect(controller.resultCount, 1);

      await tapVisible(tester, find.text('Add New Recipe'));
      await fillNewRecipeForm(tester);
      await tapVisible(tester, find.text('Save Recipe'));

      expect(controller.searchQuery, isEmpty);
      expect(controller.recipeCount, 3);
      expect(controller.resultCount, 3);

      final searchField = tester.widget<TextField>(find.byType(TextField));

      expect(searchField.controller!.text, isEmpty);
      expect(find.text('Vegetable Soup'), findsOneWidget);
      expect(find.text('3 recipes found'), findsOneWidget);
    });

    testWidgets('WT20.50 - Successful update clears active search', (
      tester,
    ) async {
      final controller = await pumpMyRecipesScreen(tester);

      await enterSearch(tester, 'pancakes');

      await tapVisible(tester, recipeAction('personal_001', 'Edit'));

      await enterRecipeField(tester, 'Recipe Name', 'Breakfast Waffles');

      await tapVisible(tester, find.text('Update Recipe'));

      expect(controller.searchQuery, isEmpty);
      expect(controller.recipeCount, 2);
      expect(controller.resultCount, 2);

      final searchField = tester.widget<TextField>(find.byType(TextField));

      expect(searchField.controller!.text, isEmpty);
      expect(find.text('Breakfast Waffles'), findsOneWidget);
      expect(find.text('Chicken Fried Rice'), findsOneWidget);
    });

    testWidgets('WT20.51 - Discarding new recipe preserves collection', (
      tester,
    ) async {
      final controller = await pumpMyRecipesScreen(tester);

      await tapVisible(tester, find.text('Add New Recipe'));

      await enterRecipeField(tester, 'Recipe Name', 'Unsaved Recipe');

      await tapVisible(tester, find.text('Cancel'));

      expect(find.text('Discard Changes?'), findsOneWidget);

      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();

      expect(find.byType(AddEditRecipeScreen), findsNothing);
      expect(controller.recipeCount, 2);
      expect(find.text('Unsaved Recipe'), findsNothing);
      expect(find.text('Homemade Pancakes'), findsOneWidget);
      expect(find.text('Chicken Fried Rice'), findsOneWidget);
    });

    testWidgets('WT20.52 - Discarding edit preserves original recipe', (
      tester,
    ) async {
      final controller = await pumpMyRecipesScreen(tester);
      final original = controller.getRecipeById('personal_001')!;

      await tapVisible(tester, recipeAction('personal_001', 'Edit'));

      await enterRecipeField(tester, 'Recipe Name', 'Unsaved Pancakes');

      await tapVisible(tester, find.text('Cancel'));
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();

      final recipe = controller.getRecipeById('personal_001')!;

      expect(controller.recipeCount, 2);
      expect(recipe.name, original.name);
      expect(recipe.version, original.version);
      expect(find.text('Homemade Pancakes'), findsOneWidget);
      expect(find.text('Unsaved Pancakes'), findsNothing);
    });

    testWidgets('WT20.53 - Deleting final recipe clears active search', (
      tester,
    ) async {
      final controller = await pumpMyRecipesScreen(
        tester,
        recipes: [createRecipe()],
      );

      await enterSearch(tester, 'pancakes');

      await openDeleteDialog(tester, 'personal_001');
      await confirmDeletion(tester);

      expect(controller.recipeCount, 0);
      expect(controller.searchQuery, isEmpty);
      expect(find.text('No Recipes Yet'), findsOneWidget);
      expect(find.byType(RecipeSearchBar), findsNothing);

      await tapVisible(tester, find.text('Add Your First Recipe'));
      await fillNewRecipeForm(tester);
      await tapVisible(tester, find.text('Save Recipe'));

      expect(controller.recipeCount, 1);
      expect(controller.searchQuery, isEmpty);
      expect(find.text('Vegetable Soup'), findsOneWidget);
      expect(find.text('1 recipe found'), findsOneWidget);
    });
  });
}
