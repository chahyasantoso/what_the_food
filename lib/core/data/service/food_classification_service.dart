import 'package:camera/camera.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:what_the_food/core/data/service/isolate_message.dart';
import 'package:what_the_food/core/data/service/isolate_service.dart';

class FoodClassificationWorker {
  final IsolateService _isolateService =
      IsolateService<CameraImage, List<ClassificationResult>>(entry: _entry);

  @pragma('vm:entry-point')
  static void _entry(InitialMessage init) async {
    IsolateService.initToken(init.token);

    final model = init.data as FoodClassificationModel?;
    final foodService = FoodClassificationService(model: model);

    List<ClassificationResult> onMessage(CameraImage payload) {
      debugPrint('Classifying image in isolate...');
      return foodService.classify(payload);
    }

    IsolateService.buildEntry(
      init.mainSend,
      onMessage: onMessage,
      onClose: foodService.close,
    );
  }

  FoodClassificationModel? _model;

  Future<void> init() async {
    final modelPath = 'assets/mobilenet.tflite';
    final options = InterpreterOptions()
      ..useNnApiForAndroid = true
      ..useMetalDelegateForIOS = true;

    final interpreter = await Interpreter.fromAsset(
      modelPath,
      options: options,
    );

    _model = FoodClassificationModel(
      interpreterAddress: interpreter.address,
      labels: ['Pizza', 'Burger', 'Salad'],
    );
  }

  Future<void> start() async {
    await init();
    await _isolateService.start<FoodClassificationModel?>(_model);
  }

  Future<List<ClassificationResult>> inferCameraImage(CameraImage image) async {
    return await _isolateService.send(image);
  }

  Future<void> close() async {
    await _isolateService.close();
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

class FoodClassificationService {
  final modelPath = 'assets/mobilenet.tflite';
  final labelsPath = 'assets/labels.txt';

  late final Interpreter _interpreter;
  late final List<String> _labels;
  late Tensor _inputTensor;
  late Tensor _outputTensor;

  FoodClassificationService({FoodClassificationModel? model}) {
    if (model != null) {
      _interpreter = Interpreter.fromAddress(model.interpreterAddress);
      _labels = model.labels;
      _inputTensor = _interpreter.getInputTensors().first;
      _outputTensor = _interpreter.getOutputTensors().first;
    } else {
      _loadModel();
      _loadLabels();
    }
  }

  factory FoodClassificationService.fromModel(FoodClassificationModel model) {
    return FoodClassificationService(model: model);
  }

  Future<void> _loadModel() async {
    final options = InterpreterOptions()
      ..useNnApiForAndroid = true
      ..useMetalDelegateForIOS = true;

    _interpreter = await Interpreter.fromAsset(modelPath, options: options);
    _inputTensor = _interpreter.getInputTensors().first;
    _outputTensor = _interpreter.getOutputTensors().first;
  }

  Future<void> _loadLabels() async {
    final labelTxt = await rootBundle.loadString(labelsPath);
    _labels = labelTxt.split('\n');
  }

  List<ClassificationResult> classify(CameraImage payload) {
    // final input = _preprocess(payload);

    // final numClasses = _outputTensor.shape.reduce((a, b) => a * b);
    // final output = Uint8List(
    //   numClasses,
    // ).reshape(_outputTensor.shape).cast<Uint8List>();

    // _interpreter.run(input, output);

    // final result = _postprocess(output);

    debugPrint('Classification model = $_labels');
    debugPrint('Input tensor = ${_inputTensor.shape}');
    debugPrint('Output tensor = ${_outputTensor.shape}');
    final result = [
      ClassificationResult('Pizza', 0.8),
      ClassificationResult('Burger', 0.15),
      ClassificationResult('Salad', 0.05),
    ];

    return result;
  }

  List<Uint8List> _preprocess(CameraImage image) {
    // convert CameraImage to RGB Uint8List
    // resize to input size

    final totalInputSize = _inputTensor.shape.reduce((a, b) => a * b);
    final rgb = Uint8List(totalInputSize);
    final result = rgb.reshape(_inputTensor.shape);

    return result as List<Uint8List>;
  }

  List<ClassificationResult> _postprocess(List<Uint8List> output) {
    // dequantize, map to labels, sort by score
    final rawOutput = output.first;
    final scale = _outputTensor.params.scale;
    final zeroPoint = _outputTensor.params.zeroPoint;

    final scores = List<double>.generate(
      rawOutput.length,
      (i) => (rawOutput[i] - zeroPoint) * scale,
    );

    final results =
        List.generate(
            scores.length,
            (i) => ClassificationResult(_labels[i], scores[i]),
          )
          ..removeWhere((result) => result.score == 0.0)
          ..sort((a, b) => b.score.compareTo(a.score));

    return results;
  }

  void close() {
    _interpreter.close();
  }
}

class ClassificationResult {
  final String label;
  final double score;

  ClassificationResult(this.label, this.score);
}
