import 'package:flutter/material.dart';
import 'package:what_the_food/core/data/service/classifier_data.dart';
import 'package:what_the_food/core/data/service/classifier_result.dart';
import 'package:what_the_food/core/data/service/classifier_service.dart';
import 'package:what_the_food/core/data/service/food_classifier.dart';
import 'package:what_the_food/core/data/service/image_adapter.dart';
import 'package:what_the_food/core/data/service/isolate_message.dart';
import 'package:what_the_food/core/data/service/isolate_service.dart';

class FoodClassifierIsolate {
  late final ClassifierService _service;
  late final IsolateService<ImageData, List<ClassifierResult>, ClassifierData>
  _isolateService;

  FoodClassifierIsolate({required ClassifierService service})
    : _service = service;

  Future<void> init() async {
    _isolateService =
        IsolateService<ImageData, List<ClassifierResult>, ClassifierData>(
          entry: _entry,
        );
    await _isolateService.init(_service.toData());
  }

  Future<List<ClassifierResult>> classify(ImageData image) {
    return _isolateService.send(image);
  }

  Future<void> dispose() async {
    await _isolateService.dispose();
    _service.dispose();
  }

  @pragma('vm:entry-point')
  static void _entry(InitialMessage init) async {
    IsolateService.initToken(init.token);

    final service = ClassifierService.fromData(init.data);
    final foodClassification = FoodClassifier(service: service);

    IsolateService.buildEntry(
      init.initSend,
      onMessage: (ImageData image) async {
        debugPrint('processing from isolate (composition)');
        return await foodClassification.classify(image);
      },
    );
  }
}
