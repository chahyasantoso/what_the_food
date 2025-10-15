import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:what_the_food/core/data/service/classifier_result.dart';
import 'package:what_the_food/core/data/service/food_classifier_isolate.dart';
import 'package:what_the_food/core/data/service/image_adapter.dart';

class ClassifierProvider extends ChangeNotifier {
  final FoodClassifierIsolate _foodClassifier;

  ClassifierProvider(FoodClassifierIsolate foodClassifier)
    : _foodClassifier = foodClassifier;

  ClassifierState _state = ClassifierInitial();
  ClassifierState get state => _state;

  Future<void> classify(ImageData imageData) async {
    if (_state is ClassifierRunning) return;

    _state = ClassifierRunning();
    notifyListeners();
    try {
      final result = await _foodClassifier.classify(imageData);
      _state = ClassifierSuccess(result);
      debugPrint('Classify success ${result[0].label}');
      notifyListeners();
    } catch (e) {
      _state = ClassifierError(e.toString());
      notifyListeners();
    }
  }

  final _streamController = StreamController<String>.broadcast();
  Stream<String> get result => _streamController.stream;

  bool isBusy = false;

  Future<void> startLiveClassify(CameraImage cameraImage) async {
    if (isBusy) return;
    isBusy = true;

    final adapter = ImageAdapter.fromCameraImage(cameraImage);
    final res = await _foodClassifier.classify(adapter.data);
    if (!_streamController.isClosed) _streamController.add(res[0].label);

    isBusy = false;
  }

  @override
  void dispose() {
    _streamController.close();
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
