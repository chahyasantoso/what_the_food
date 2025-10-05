import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:what_the_food/core/data/service/isolate_message.dart';
import 'package:what_the_food/core/data/service/isolate_service.dart';

class FoodClassificationService {
  final modelPath = 'assets/mobilenet.tflite';
  final labelsPath = 'assets/labels.txt';

  late final Interpreter _interpreter;
  late final List<String> _labels;

  Tensor get _inputTensor => _interpreter.getInputTensors().first;
  Tensor get _outputTensor => _interpreter.getOutputTensors().first;

  FoodClassificationService({FoodClassificationModel? model}) {
    if (model != null) {
      _interpreter = Interpreter.fromAddress(model.interpreterAddress);
      _labels = model.labels;
    } else {
      _initModel();
    }
  }

  factory FoodClassificationService.fromModel(FoodClassificationModel model) {
    return FoodClassificationService(model: model);
  }

  Future<void> _initModel() async {
    await _loadModelFromAsset();
    await _loadLabelsFromAsset();
    _startIsolate();
  }

  Future<void> _loadModelFromAsset() async {
    final options = InterpreterOptions()
      ..useNnApiForAndroid = true
      ..useMetalDelegateForIOS = true;

    _interpreter = await Interpreter.fromAsset(modelPath, options: options);
  }

  Future<void> _loadLabelsFromAsset() async {
    final labelTxt = await rootBundle.loadString(labelsPath);
    _labels = labelTxt.split('\n');
  }

  List<ClassificationResult> _classify(CameraImage payload) {
    final result = [
      ClassificationResult('Pizza', 0.8),
      ClassificationResult('Burger', 0.15),
      ClassificationResult('Salad', 0.05),
    ];
    return result;
  }

  List<Uint8List> _preprocess(CameraImage image) {
    throw UnimplementedError();
  }

  List<ClassificationResult> _postprocess(List<Uint8List> output) {
    throw UnimplementedError();
  }

  IsolateService? _isolateService;

  Future<void> _startIsolate() async {
    if (_isolateService != null) return;

    _isolateService = IsolateService<CameraImage, List<ClassificationResult>>(
      entry: _entry,
    );
    final foodModel = FoodClassificationModel(
      interpreterAddress: _interpreter.address,
      labels: _labels,
    );
    await _isolateService?.init(foodModel);
  }

  Future<List<ClassificationResult>> classify(
    CameraImage image, {
    bool debug = false,
  }) async {
    final isolateService = _isolateService;
    if (isolateService == null) {
      if (!debug) debugPrint("processing from main");
      return _classify(image);
    } else {
      return await isolateService.send(image);
    }
  }

  Future<void> _stopIsolate() async {
    await _isolateService?.dispose();
    _isolateService = null;
  }

  Future<void> dispose() async {
    await _stopIsolate();
    _interpreter.close();
  }

  @pragma('vm:entry-point')
  static void _entry(InitialMessage init) async {
    IsolateService.initToken(init.token);

    // karena gak bisa load asset di worker
    // maka kirim data asset di init
    final foodService = FoodClassificationService.fromModel(
      init.data as FoodClassificationModel,
    );

    IsolateService.buildEntry(
      init.mainSend,
      onMessage: (CameraImage image) {
        debugPrint("processing from isolate");
        return foodService.classify(image, debug: true);
      },
    );
  }
}

class FoodClassificationModel {
  final int interpreterAddress;
  final List<String> labels;

  FoodClassificationModel({
    required this.interpreterAddress,
    required this.labels,
  });
}

class ClassificationResult {
  final String label;
  final double score;

  ClassificationResult(this.label, this.score);
}
