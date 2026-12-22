
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

class ApiService {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  Future<List<Category>> getCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/categories.php'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      List categoriesJson = data['categories'];

      return categoriesJson
          .map((item) => Category.fromJson(item))
          .toList();
    } else {
      throw Exception('Грешка при преземање категории');
    }
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final response = await http.get(
      Uri.parse('$baseUrl/filter.php?c=${Uri.encodeComponent(category)}'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      List mealsJson = data['meals'] ?? [];

      return mealsJson
          .map((item) => Meal.fromJson(item))
          .toList();
    } else {
      throw Exception('Грешка при преземање јадења');
    }
  }

  Future<List<Meal>> searchMeals(String query) async {
    final response = await http.get(
      Uri.parse('$baseUrl/search.php?s=${Uri.encodeComponent(query)}'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      List mealsJson = data['meals'] ?? [];

      return mealsJson
          .map((item) => Meal.fromJson(item))
          .toList();
    } else {
      throw Exception('Грешка при пребарување');
    }
  }

  Future<Meal?> getMealDetails(String id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/lookup.php?i=$id'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      List mealsJson = data['meals'] ?? [];

      if (mealsJson.isNotEmpty) {
        return Meal.fromJson(mealsJson[0]);
      }

      return null;
    } else {
      throw Exception('Грешка при преземање рецепт');
    }
  }

  Future<Meal?> getRandomMeal() async {
    final response = await http.get(
      Uri.parse('$baseUrl/random.php'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      List mealsJson = data['meals'] ?? [];

      if (mealsJson.isNotEmpty) {
        return Meal.fromJson(mealsJson[0]);
      }

      return null;
    } else {
      throw Exception('Грешка при преземање random рецепт');
    }
  }
}

