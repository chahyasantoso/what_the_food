import 'dart:convert';

import 'package:flutter/cupertino.dart';
import "package:http/http.dart" as http;

class ApiServiceHttp {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<SearchMealResponse> searchMeal(String query) async {
    final response = await http.get(Uri.parse('$_baseUrl/search.php?s=$query'));
    debugPrint('Response $response');
    if (response.statusCode == 200) {
      return SearchMealResponse.fromJson(jsonDecode(response.body));
    } else {
      throw ApiException("Failed to search");
    }
  }
}

class ApiException implements Exception {
  final String message;

  ApiException(this.message);

  @override
  String toString() => message;
}

class SearchMealResponse {
  final List<Meal> meals;

  SearchMealResponse({
    required this.meals,
  });

  factory SearchMealResponse.fromJson(Map<String, dynamic> json) {
    debugPrint('Json $json');
    final meals = json["meals"];
    if (meals == null) return SearchMealResponse(meals: []);

    return SearchMealResponse(
      meals: List<Meal>.from(
        meals.map((x) => Meal.fromJson(x)),
      ),
    );
  }
}

class Ingredient {
  final String name;
  final String measure;
  Ingredient(this.name, this.measure);
}

class Meal {
  final String id;
  final String name;
  final String thumb;
  final List<Ingredient> ingredients;
  final String instruction;

  Meal({
    required this.id,
    required this.name,
    required this.thumb,
    required this.ingredients,
    required this.instruction,
  });

  Meal copyWith({
    String? id,
    String? name,
    String? thumb,
    List<Ingredient>? ingredients,
    String? instruction,
  }) => Meal(
    id: id ?? this.id,
    name: name ?? this.name,
    thumb: thumb ?? this.thumb,
    ingredients: ingredients ?? this.ingredients,
    instruction: instruction ?? this.instruction,
  );

  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <Ingredient>[];

    for (int i = 1; i <= 20; i++) {
      final ingredientKey = 'strIngredient$i';
      final measureKey = 'strMeasure$i';

      if (!json.containsKey(ingredientKey) || !json.containsKey(measureKey)) {
        throw FormatException('Missing key');
      }

      final String name = json[ingredientKey]?.toString().trim() ?? '';
      final String measure = json[measureKey]?.toString().trim() ?? '';
      if (name.isNotEmpty) {
        ingredients.add(Ingredient(name, measure));
      }
    }

    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      thumb: json['strMealThumb'] ?? '',
      ingredients: ingredients,
      instruction: json['strInstructions']?.toString().trim() ?? '',
    );
  }
}
