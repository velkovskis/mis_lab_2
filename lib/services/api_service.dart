import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<Map<String, dynamic>> _get(String path) async {
    final response = await http.get(Uri.parse('$baseUrl/$path'));
    if (response.statusCode != 200) {
      throw Exception('Request failed: ${response.statusCode}');
    }
    return jsonDecode(response.body);
  }

  Future<List<Category>> getCategories() async {
    final data = await _get('categories.php');
    final List categories = data['categories'];
    return categories.map((json) => Category.fromJson(json)).toList();
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final data = await _get(
      'filter.php?c=${Uri.encodeQueryComponent(category)}',
    );
    final List meals = data['meals'] ?? [];
    return meals.map((json) => Meal.fromJson(json)).toList();
  }

  Future<List<Meal>> searchMeals(String query) async {
    final data = await _get('search.php?s=${Uri.encodeQueryComponent(query)}');
    // "meals" is null when nothing is found
    final List meals = data['meals'] ?? [];
    return meals.map((json) => Meal.fromJson(json)).toList();
  }

  Future<MealDetail> getMealDetail(String id) async {
    final data = await _get('lookup.php?i=$id');
    return MealDetail.fromJson(data['meals'][0]);
  }

  Future<MealDetail> getRandomMeal() async {
    final data = await _get('random.php');
    return MealDetail.fromJson(data['meals'][0]);
  }
}
