import 'package:what_the_food/core/data/service/classifier_result.dart';
import 'package:what_the_food/core/data/service/food_classifier.dart';
import 'package:what_the_food/core/data/service/food_classifier_model.dart';
import 'package:what_the_food/core/data/service/image_adapter.dart';
import 'package:what_the_food/core/data/service/isolate_message.dart';
import 'package:what_the_food/core/data/service/isolate_service.dart';
import 'package:what_the_food/core/data/service/model_metadata.dart';

class FoodClassifierIsolate {
  final FoodClassifierModel _model;
  final IsolateService _isolateService;

  FoodClassifierIsolate({
    required FoodClassifierModel model,
    required IsolateService isolateService,
  }) : _model = model,
       _isolateService = isolateService;

  Future<void> init() async {
    await _isolateService.init(_entry, _model.toModelInfo());
  }

  Future<List<ClassifierResult>> classify(ImageData imageData) {
    return _isolateService.send(imageData);
  }

  void dispose() {
    _model.dispose();
    _isolateService.dispose();
  }

  @pragma('vm:entry-point')
  static void _entry(InitialMessage<ModelInfo> init) async {
    IsolateService.initToken(init.token);

    final metadata = init.data;
    if (metadata == null) throw ('Init failed, no metadata');

    final model = FoodClassifierModel.fromMetadata(metadata);
    final foodClassification = FoodClassifier(model: model);

    IsolateService.buildEntry<ImageData, List<ClassifierResult>>(
      init.initSend,
      onMessage: foodClassification.classify,
    );
  }
}
