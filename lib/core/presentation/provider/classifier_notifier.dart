import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:what_the_food/core/data/service/food_classifier_isolate.dart';

abstract class ClassifierNotifier extends ChangeNotifier {
  final FoodClassifierIsolate foodClassifier;

  ClassifierNotifier(this.foodClassifier);

  ClassifyState get classifyState;
  bool get isReady;
  bool get isBusy => classifyState is ClassifyRunning;

  Future<void> classify();

  @override
  void dispose() {
    foodClassifier.dispose();
    super.dispose();
  }
}

sealed class ClassifyState {}

class ClassifyInitial extends ClassifyState {}

class ClassifyRunning extends ClassifyState {}

class ClassifySuccess extends ClassifyState {
  final String result;
  ClassifySuccess(this.result);
}

class ClassifyError extends ClassifyState {
  final String message;
  ClassifyError(this.message);
}
