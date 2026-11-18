import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:resepku/models/recipe.dart';
import 'package:resepku/services/recipe_service.dart';

void main() {
  group('Recipe.fromJson', () {
    test('membaca rating 5 (int) sebagai 5.0 (double)', () {
      final recipe = Recipe.fromJson({'id': 1, 'name': 'Rendang', 'rating': 5});

      expect(recipe.rating, isA<double>());
      expect(recipe.rating, 5.0);
    });

    test('memberi nilai bawaan untuk field yang tidak ada', () {
      // Hanya id dan name, seperti sebagian respons POST
      final recipe = Recipe.fromJson({'id': 2, 'name': 'Soto'});

      expect(recipe.cuisine, '-');
      expect(recipe.difficulty, '-');
      expect(recipe.prepTimeMinutes, 0);
      expect(recipe.cookTimeMinutes, 0);
      expect(recipe.servings, 1);
      expect(recipe.caloriesPerServing, 0);
      expect(recipe.rating, 0.0);
      expect(recipe.image, '');
      expect(recipe.ingredients, isEmpty);
      expect(recipe.instructions, isEmpty);
    });
  });

  group('RecipeService.fetchRecipes', () {
    test('mengembalikan List<Recipe> dari respons palsu', () async {
      // MockClient menggantikan server: tidak ada request ke internet
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/recipes');
        expect(request.url.queryParameters['limit'], '50');

        return http.Response(
          jsonEncode({
            'recipes': [
              {
                'id': 1,
                'name': 'Rendang',
                'cuisine': 'Indonesian',
                'rating': 5,
                'ingredients': ['Daging sapi', 'Santan'],
              },
              {
                'id': 2,
                'name': 'Pasta',
                'cuisine': 'Italian',
                'rating': 4.5,
              },
            ],
            'total': 2,
            'skip': 0,
            'limit': 50,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final service = RecipeService(client: client);

      final recipes = await service.fetchRecipes();

      expect(recipes, isA<List<Recipe>>());
      expect(recipes, hasLength(2));
      expect(recipes[0].name, 'Rendang');
      expect(recipes[0].rating, 5.0);
      expect(recipes[0].ingredients, ['Daging sapi', 'Santan']);
      expect(recipes[1].cuisine, 'Italian');
      expect(recipes[1].rating, 4.5);
    });

    test('melempar RecipeServiceException jika status 404', () async {
      final client = MockClient(
        (request) async => http.Response('Not Found', 404),
      );
      final service = RecipeService(client: client);

      await expectLater(
        service.fetchRecipes(),
        throwsA(isA<RecipeServiceException>()),
      );
    });
  });
}
