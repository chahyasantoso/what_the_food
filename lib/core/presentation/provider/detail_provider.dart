import 'package:flutter/material.dart';
import 'package:what_the_food/core/data/service/mealdb_api_service.dart';

class DetailProvider extends ChangeNotifier {
  final ApiServiceHttp _mealDbService;

  DetailProvider(this._mealDbService);

  DetailState _detailState = DetailInitial();
  DetailState get detailState => _detailState;

  Future<void> searchMeal(String query) async {
    _detailState = DetailLoading();
    notifyListeners();
    try {
      final result = await _mealDbService.searchMeal(query);
      debugPrint('Hasil ${result.meals}');
      _detailState = DetailSuccess(result.meals);
      notifyListeners();
    } catch (e) {
      _detailState = DetailError(e.toString());
      notifyListeners();
    }
  }
}

sealed class DetailState {}

class DetailInitial extends DetailState {}

class DetailLoading extends DetailState {}

class DetailSuccess extends DetailState {
  final List<Meal> meals;
  DetailSuccess(this.meals);
}

class DetailError extends DetailState {
  final String message;
  DetailError(this.message);
}
