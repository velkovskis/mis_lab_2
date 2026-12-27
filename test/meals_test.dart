import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mis_lab2/models/meal_detail.dart';
import 'package:mis_lab2/screens/meals_screen.dart';

void main() {
  test('MealDetail skips empty ingredients and missing YouTube link', () {
    final meal = MealDetail.fromJson({
      'strMeal': 'Toast',
      'strIngredient1': 'Bread',
      'strMeasure1': '2 slices ',
      'strIngredient2': 'Salt',
      'strMeasure2': ' ',
      'strIngredient3': '',
      'strIngredient4': null,
      'strYoutube': null,
    });

    expect(meal.ingredients, ['2 slices Bread', 'Salt']);
    expect(meal.youtubeUrl, '');
  });

  testWidgets('search shows only meals from the category', (tester) async {
    final client = MockClient((request) async {
      final isSearch = request.url.path.endsWith('search.php');
      final meals = isSearch
          ? [
              // matched by the API, but not by name
              {'idMeal': '1', 'strMeal': 'Bouillabaisse'},
              // from another category
              {'idMeal': '9', 'strMeal': 'Beef Soup'},
            ]
          : [
              {'idMeal': '1', 'strMeal': 'Bouillabaisse'},
              // matched by name, but missing from the API result
              {'idMeal': '2', 'strMeal': 'Fish Soup'},
              {'idMeal': '3', 'strMeal': 'Sushi'},
            ];
      return http.Response(jsonEncode({'meals': meals}), 200);
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(
        const MaterialApp(home: MealsScreen(category: 'Seafood')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sushi'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'soup');
      await tester.pumpAndSettle();

      expect(find.text('Bouillabaisse'), findsOneWidget);
      expect(find.text('Fish Soup'), findsOneWidget);
      expect(find.text('Beef Soup'), findsNothing);
      expect(find.text('Sushi'), findsNothing);
    }, () => client);
  });
}
