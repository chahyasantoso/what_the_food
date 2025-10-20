import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:what_the_food/core/data/service/classifier_result.dart';
import 'package:what_the_food/core/data/service/food_classifier_isolate.dart';

abstract class ClassifierNotifier extends ChangeNotifier {
  final FoodClassifierIsolate foodClassifier;
  ClassifierNotifier(this.foodClassifier);

  ClassifyState get classifyState;
  ClassifierResult? get topResult;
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
  final XFile source;
  final List<ClassifierResult> result;
  ClassifySuccess(this.source, this.result);
}

class ClassifyError extends ClassifyState {
  final String message;
  ClassifyError(this.message);
}
