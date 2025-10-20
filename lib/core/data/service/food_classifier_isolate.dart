import 'package:what_the_food/core/data/service/classifier_model.dart';
import 'package:what_the_food/core/data/service/classifier_result.dart';
import 'package:what_the_food/core/data/service/food_classifier.dart';
import 'package:what_the_food/core/data/service/image_adapter.dart';
import 'package:what_the_food/core/data/service/isolate_message.dart';
import 'package:what_the_food/core/data/service/isolate_service.dart';
import 'package:what_the_food/core/data/service/model_info.dart';

class FoodClassifierIsolate {
  final ClassifierModel _model;
  final IsolateService _isolateService;

  FoodClassifierIsolate({
    required ClassifierModel model,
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

    final modelInfo = init.data;
    if (modelInfo == null) throw ('Init failed, no metadata');

    final foodModel = ClassifierModel.fromModelInfo(modelInfo);
    final foodClassifier = FoodClassifier(model: foodModel);

    IsolateService.buildEntry<ImageData, List<ClassifierResult>>(
      init.initSend,
      onMessage: (imageData) {
        return foodClassifier.classify(imageData, isTop3: true);
      },
    );
  }
}
