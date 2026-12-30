import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_detail.dart';

/// Сите повици кон TheMealDB се на едно место.
class MealApiService {
  MealApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<Category>> getCategories() async {
    final items = await _getList('categories.php', 'categories');
    return items.map(Category.fromJson).toList();
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final items = await _getList('filter.php', 'meals', {'c': category});
    return items.map(Meal.fromJson).toList();
  }

  /// search.php пребарува низ сите категории, па резултатите
  /// се филтрираат за да останат само тие од избраната категорија.
  Future<List<Meal>> searchMeals(String query, String category) async {
    final items = await _getList('search.php', 'meals', {'s': query});
    return items
        .where((item) => item['strCategory'] == category)
        .map(Meal.fromJson)
        .toList();
  }

  Future<MealDetail> getMealById(String id) async {
    final items = await _getList('lookup.php', 'meals', {'i': id});
    if (items.isEmpty) throw Exception('Рецептот не е пронајден');
    return MealDetail.fromJson(items.first);
  }

  Future<MealDetail> getRandomMeal() async {
    final items = await _getList('random.php', 'meals');
    if (items.isEmpty) throw Exception('Рецептот не е пронајден');
    return MealDetail.fromJson(items.first);
  }

  Future<List<Map<String, dynamic>>> _getList(
    String endpoint,
    String key, [
    Map<String, String>? params,
  ]) async {
    final uri =
        Uri.https('www.themealdb.com', '/api/json/v1/1/$endpoint', params);
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Грешка од серверот: ${response.statusCode}');
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    // Кога нема резултати, API-то враќа {"meals": null}.
    final list = data[key];
    return list is List ? list.cast<Map<String, dynamic>>() : [];
  }
}
