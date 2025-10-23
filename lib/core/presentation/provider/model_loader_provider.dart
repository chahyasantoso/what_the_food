import 'package:flutter/material.dart';
import 'package:what_the_food/core/data/service/classifier_model.dart';
import 'package:what_the_food/core/data/service/food_classifier_isolate.dart';
import 'package:what_the_food/core/data/service/isolate_service.dart';

class ModelLoaderProvider extends ChangeNotifier {
  final String _modelName;
  final String _modelPath;
  final String _labelPath;
  final IsolateService _isolateService;

  ModelLoaderProvider({
    required String modelName,
    required String modelPath,
    required String labelPath,
    required IsolateService isolateService,
  }) : _modelName = modelName,
       _modelPath = modelPath,
       _labelPath = labelPath,
       _isolateService = isolateService;

  LoaderState _loaderState = LoaderLoading('Loading');
  LoaderState get loaderState => _loaderState;

  Future<void> load() async {
    late ClassifierModel model;

    _loaderState = LoaderLoading('Loading model from firebase');
    notifyListeners();
    try {
      model = await ClassifierModel.fromFirebase(
        modelName: _modelName,
        labelPath: _labelPath,
      ).timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('loading firebase model error ${e.toString()}');

      _loaderState = LoaderLoading('Loading model from asset');
      notifyListeners();
      try {
        model = await ClassifierModel.fromAsset(
          modelPath: _modelPath,
          labelPath: _labelPath,
        );
      } catch (e) {
        _loaderState = LoaderError('Loading model error');
        notifyListeners();
        return;
      }
    }
    _loaderState = LoaderLoading('Loading model success');
    notifyListeners();

    await _startClassifierIsolate(model);
  }

  Future<void> _startClassifierIsolate(ClassifierModel model) async {
    _loaderState = LoaderLoading('Starting classifier isolate');
    notifyListeners();
    try {
      final classifierIsolate = FoodClassifierIsolate(
        model: model,
        isolateService: _isolateService,
      );
      await classifierIsolate.init();

      _loaderState = LoaderLoading('All done');
      notifyListeners();
      await Future.delayed(Duration(seconds: 1));

      _loaderState = LoaderReady(
        model: model,
        classifier: classifierIsolate,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Classifier isolate error ${e.toString()}');

      _loaderState = LoaderError('Starting classifier isolate error');
      notifyListeners();
    }
  }
}

sealed class LoaderState {}

class LoaderLoading extends LoaderState {
  final String message;
  LoaderLoading(this.message);
}

class LoaderReady extends LoaderState {
  final ClassifierModel model;
  final FoodClassifierIsolate classifier;
  LoaderReady({required this.model, required this.classifier});
}

class LoaderError extends LoaderState {
  final String message;
  LoaderError(this.message);
}
