import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipes_app/screens/categories_screen.dart';
import 'package:recipes_app/services/meal_api_service.dart';

const _recipe = {
  'idMeal': '1',
  'strMeal': 'Beef Stew',
  'strMealThumb': '',
  'strCategory': 'Beef',
  'strInstructions': 'Cook slowly.',
  'strIngredient1': 'Carrot',
  'strMeasure1': '2',
  'strIngredient2': '',
  'strIngredient3': null,
  'strYoutube': 'https://www.youtube.com/watch?v=x',
};

MealApiService _fakeService() {
  return MealApiService(
    client: MockClient((request) async {
      final Object body = switch (request.url.pathSegments.last) {
        'categories.php' => {
            'categories': [
              for (final name in ['Beef', 'Dessert'])
                {
                  'idCategory': name,
                  'strCategory': name,
                  'strCategoryThumb': '',
                  'strCategoryDescription': 'About $name',
                }
            ]
          },
        'search.php' => {
            'meals': request.url.queryParameters['s'] == 'zzz'
                ? null
                : [
                    _recipe,
                    {..._recipe, 'strMeal': 'Beef Cake', 'strCategory': 'Dessert'}
                  ]
          },
        _ => {
            'meals': [_recipe]
          },
      };
      return http.Response(jsonEncode(body), 200);
    }),
  );
}

void main() {
  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: CategoriesScreen(service: _fakeService())),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('пребарување на категории', (tester) async {
    await start(tester);
    expect(find.text('Dessert'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'bee');
    await tester.pumpAndSettle();
    expect(find.text('Beef'), findsOneWidget);
    expect(find.text('Dessert'), findsNothing);
  });

  testWidgets('категорија, пребарување, детален рецепт', (tester) async {
    await start(tester);
    await tester.tap(find.text('Beef'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'beef');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Beef Stew'), findsOneWidget);
    expect(find.text('Beef Cake'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Нема резултати'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beef Stew'));
    await tester.pumpAndSettle();
    expect(find.text('Carrot'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets('рандом рецепт', (tester) async {
    await start(tester);
    await tester.tap(find.byIcon(Icons.shuffle));
    await tester.pumpAndSettle();
    expect(find.text('Рецепт на денот'), findsOneWidget);
    expect(find.text('Beef Stew'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Гледај на YouTube'), 200);
    expect(find.text('Гледај на YouTube'), findsOneWidget);
  });
}
