import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/core/theme/app_theme.dart';
import 'package:smart_cook/views/home/home_screen.dart';
import 'package:smart_cook/widgets/home/kitchen_summary_card.dart';
import 'package:smart_cook/widgets/home/recommendation_banner.dart';
import 'package:smart_cook/widgets/home/featured_recipes_section.dart';
import 'package:smart_cook/widgets/recipe/recipe_card.dart';
import 'package:smart_cook/views/recipes/recipe_details_screen.dart';

Widget buildTestApp({
  VoidCallback? onBrowseRecipes,
  VoidCallback? onIngredients,
  VoidCallback? onFavourites,
  VoidCallback? onMyRecipes,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: HomeScreen(
      onBrowseRecipes: onBrowseRecipes,
      onIngredients: onIngredients,
      onFavourites: onFavourites,
      onMyRecipes: onMyRecipes,
    ),
  );
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> openLogoutDialog(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Account menu'));
  await tester.pumpAndSettle();

  await tester.tap(find.text('Logout'));
  await tester.pumpAndSettle();
}

void main() {
  group('Home Screen Widget Tests', () {
    testWidgets('WT12.1 - Initial branding and welcome section', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Smart Cook'), findsOneWidget);
      expect(find.text('Hello, Chef!'), findsOneWidget);
      expect(find.text('What would you like to cook today?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('WT12.2 - Recommendation Banner content', (tester) async {
      await tester.pumpWidget(buildTestApp());

      expect(find.byType(RecommendationBanner), findsOneWidget);
      expect(find.text("What's in your kitchen?"), findsOneWidget);
      expect(
        find.text(
          'Discover delicious recipes using the ingredients you already have.',
        ),
        findsOneWidget,
      );
      expect(find.text('Find Matching Recipes'), findsOneWidget);
    });

    testWidgets('WT12.3 - Kitchen Summary Cards display', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tester.ensureVisible(find.text('Your Kitchen'));
      await tester.pumpAndSettle();

      expect(find.text('Your Kitchen'), findsOneWidget);
      expect(find.byType(KitchenSummaryCard), findsNWidgets(4));
      expect(find.text('Ingredients'), findsOneWidget);
      expect(find.text('My Recipes'), findsOneWidget);
      expect(find.text('Favourites'), findsOneWidget);
      expect(find.text('Browse Recipes'), findsOneWidget);
      expect(find.text('0'), findsNWidgets(3));
      expect(find.text('Explore'), findsNothing);
    });

    testWidgets('WT12.4 - Ingredients callback', (tester) async {
      var called = false;

      await tester.pumpWidget(buildTestApp(onIngredients: () => called = true));

      await tapVisible(tester, find.text('Ingredients'));

      expect(called, isTrue);
    });

    testWidgets('WT12.5 - My Recipes callback', (tester) async {
      var called = false;

      await tester.pumpWidget(buildTestApp(onMyRecipes: () => called = true));

      await tapVisible(tester, find.text('My Recipes'));

      expect(called, isTrue);
    });

    testWidgets('WT12.6 - Favourites callback', (tester) async {
      var called = false;

      await tester.pumpWidget(buildTestApp(onFavourites: () => called = true));

      await tapVisible(tester, find.text('Favourites'));

      expect(called, isTrue);
    });

    testWidgets('WT12.7 - Browse Recipes callback', (tester) async {
      var called = false;

      await tester.pumpWidget(
        buildTestApp(onBrowseRecipes: () => called = true),
      );

      await tapVisible(tester, find.text('Browse Recipes'));

      expect(called, isTrue);
    });

    testWidgets('WT12.8 - Featured Recipes display', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tester.ensureVisible(find.text('Featured Recipes'));
      await tester.pumpAndSettle();

      expect(find.byType(FeaturedRecipesSection), findsOneWidget);
      expect(find.text('Featured Recipes'), findsOneWidget);
      expect(find.text('View All'), findsOneWidget);
      expect(find.byType(RecipeCard), findsNWidgets(2));
      expect(find.text('Vegetable Fried Rice'), findsOneWidget);
      expect(find.text('Vegetable Pasta'), findsOneWidget);
    });

    testWidgets('WT12.9 - View All callback', (tester) async {
      var called = false;

      await tester.pumpWidget(
        buildTestApp(onBrowseRecipes: () => called = true),
      );

      await tapVisible(tester, find.text('View All'));

      expect(called, isTrue);
    });

    testWidgets('WT12.10 - Recommendation button feedback', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapVisible(tester, find.text('Find Matching Recipes'));

      expect(
        find.text('Recipe recommendations will be available soon.'),
        findsOneWidget,
      );
    });

    testWidgets('WT12.11 - Featured Recipe navigation', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tapVisible(tester, find.text('Vegetable Fried Rice'));
      await tester.pumpAndSettle();

      expect(find.byType(RecipeDetailsScreen), findsOneWidget);
      expect(find.text('Recipe Details'), findsOneWidget);
      expect(find.text('Vegetable Fried Rice'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(RecipeDetailsScreen), findsNothing);
    });

    testWidgets('WT12.12 - Favourite button feedback', (tester) async {
      await tester.pumpWidget(buildTestApp());

      final favouriteButton = find.descendant(
        of: find.byType(RecipeCard).first,
        matching: find.byTooltip('Add to favourites'),
      );

      await tapVisible(tester, favouriteButton);

      expect(
        find.text('Favourite functionality will be available soon.'),
        findsOneWidget,
      );
    });

    testWidgets('WT12.13 - Account Menu display', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tester.tap(find.byTooltip('Account menu'));
      await tester.pumpAndSettle();

      expect(find.text('Logout'), findsOneWidget);
    });

    testWidgets('WT12.14 - Logout confirmation dialog', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await openLogoutDialog(tester);

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.text('Are you sure you want to log out of your account?'),
        findsOneWidget,
      );
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('WT12.15 - Cancel logout', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await openLogoutDialog(tester);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(
        find.text('Logout functionality will be available soon.'),
        findsNothing,
      );
    });

    testWidgets('WT12.16 - Confirm logout feedback', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await openLogoutDialog(tester);

      final logoutButton = find.widgetWithText(ElevatedButton, 'Logout');

      await tester.tap(logoutButton);
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(
        find.text('Logout functionality will be available soon.'),
        findsOneWidget,
      );
    });
  });
}
