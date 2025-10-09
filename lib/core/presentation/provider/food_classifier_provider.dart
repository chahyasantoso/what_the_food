import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:what_the_food/core/data/service/classifier_result.dart';
import 'package:what_the_food/core/data/service/food_classifier_isolate.dart';
import 'package:what_the_food/core/data/service/image_adapter.dart';

class FoodClassifierProvider extends ChangeNotifier {
  final FoodClassifierIsolate _foodClassifier;

  FoodClassifierProvider(FoodClassifierIsolate foodClassifier)
    : _foodClassifier = foodClassifier;

  ClassifierState _state = ClassifierInitial();
  ClassifierState get state => _state;

  String? _topResult;
  String? get topResult => _topResult;

  Future<void> classify(ImageData imageData) async {
    if (_state is ClassifierRunning) return;

    _state = ClassifierRunning();
    notifyListeners();
    try {
      final result = await _foodClassifier.classify(imageData);
      _topResult = result[0].label;
      _state = ClassifierSuccess(result);
      notifyListeners();
    } catch (e) {
      _topResult = null;
      _state = ClassifierError(e.toString());
      notifyListeners();
    }
  }

  StreamSubscription<ImageData>? _sub;

  void startLiveClassify(Stream<ImageData> frames) {
    _sub?.cancel();
    _sub = frames.listen((ImageData imageData) {
      classify(imageData);
    });
  }

  void stopLiveClassify() {
    _sub?.cancel();
    _sub = null;
    _state = ClassifierInitial();
    _topResult = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _foodClassifier.dispose();
    super.dispose();
  }
}

sealed class ClassifierState {}

class ClassifierInitial extends ClassifierState {}

class ClassifierRunning extends ClassifierState {}

class ClassifierSuccess extends ClassifierState {
  final List<ClassifierResult> result;
  ClassifierSuccess(this.result);
}

class ClassifierError extends ClassifierState {
  final String message;
  ClassifierError(this.message);
}
