import 'package:flutter/material.dart';
import 'package:what_the_food/core/data/service/api_service_http.dart';
import 'package:what_the_food/core/data/service/gemini_service.dart';

class DetailProvider extends ChangeNotifier {
  final ApiServiceHttp _mealDbService;
  final GeminiService _geminiService;

  DetailProvider(this._mealDbService, this._geminiService);

  MealState _mealState = MealInitial();
  MealState get mealState => _mealState;

  NutritionState _nutritionState = NutritionInitial();
  NutritionState get nutritionState => _nutritionState;

  void resetState() {
    _mealState = MealInitial();
    _nutritionState = NutritionInitial();
  }

  Future<void> searchMeal(String query) async {
    _mealState = MealLoading();
    notifyListeners();
    try {
      final result = await _mealDbService.searchMeal(query);
      _mealState = MealSuccess(result.meals);
      notifyListeners();
    } catch (e) {
      debugPrint('Mealdb error ${e.toString()}');

      _mealState = MealError('Search meal error, try again');
      notifyListeners();
    }
  }

  Future<void> fetchNutrition(String query) async {
    _nutritionState = NutritionLoading();
    notifyListeners();
    try {
      final result = await _geminiService.generateNutritionContent(
        foodItem: query,
      );
      _nutritionState = NutritionSuccess(result.nutritionInfo);
      notifyListeners();
    } catch (e) {
      debugPrint('fetchNutrient error ${e.toString()}');

      _nutritionState = NutritionError('Fetch nutrient error, try again');
      notifyListeners();
    }
  }
}

sealed class MealState {}

class MealInitial extends MealState {}

class MealLoading extends MealState {}

class MealSuccess extends MealState {
  final List<Meal> meals;
  MealSuccess(this.meals);
}

class MealError extends MealState {
  final String message;
  MealError(this.message);
}

sealed class NutritionState {}

class NutritionInitial extends NutritionState {}

class NutritionLoading extends NutritionState {}

class NutritionSuccess extends NutritionState {
  final NutritionInfo? info;
  NutritionSuccess(this.info);
}

class NutritionError extends NutritionState {
  final String message;
  NutritionError(this.message);
}
