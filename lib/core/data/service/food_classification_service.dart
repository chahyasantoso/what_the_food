import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:what_the_food/core/data/service/isolate_message.dart';
import 'package:what_the_food/core/data/service/isolate_service.dart';
import 'package:what_the_food/core/data/utils/image_utils.dart';

abstract class FoodClassificationService {
  final _modelPath = 'assets/mobilenet.tflite';
  final _labelsPath = 'assets/labels.txt';

  late final Interpreter _interpreter;
  late final List<String> _labels;

  Tensor get _inputTensor => _interpreter.getInputTensors().first;
  Tensor get _outputTensor => _interpreter.getOutputTensors().first;

  Future<void> init() async {
    await _loadModel();
    await _loadLabels();
  }

  Future<void> _loadModel() async {
    final options = InterpreterOptions()
      ..useNnApiForAndroid = true
      ..useMetalDelegateForIOS = true;

    _interpreter = await Interpreter.fromAsset(_modelPath, options: options);
  }

  Future<void> _loadLabels() async {
    final labelTxt = await rootBundle.loadString(_labelsPath);
    _labels = labelTxt.split('\n');
  }

  Future<List<ClassificationResult>> classify(CameraImage image) async {
    final input = _preprocess(image);
    final output = Uint8List(_outputTensor.shape.reduce((a, b) => a * b));

    _interpreter.run(input, output);

    final result = _postprocess(output);
    return result;
  }

  Uint8List _preprocess(CameraImage cameraImage) {
    final image = ImageUtils.convertCameraImage(cameraImage);

    final height = _inputTensor.shape[1];
    final width = _inputTensor.shape[2];
    img.Image imageInput = img.copyResize(image!, width: width, height: height);

    return imageInput.getBytes(order: img.ChannelOrder.rgb);
  }

  List<ClassificationResult> _postprocess(Uint8List output) {
    final scale = _outputTensor.params.scale;
    final zero = _outputTensor.params.zeroPoint;
    final result = List<ClassificationResult>.generate(output.length, (i) {
      final score = (output[i] - zero) * scale;
      return ClassificationResult(_labels[i], score);
    });

    return result
      ..removeWhere((res) => res.score == zero)
      ..sort((a, b) => b.score.compareTo(a.score));
  }

  Future<void> dispose() async {
    _interpreter.close();
  }
}

class WorkerClassificationService extends FoodClassificationService {
  final FoodModelConfig model;

  WorkerClassificationService(this.model);

  @override
  Future<void> init() async {
    _interpreter = Interpreter.fromAddress(model.interpreterAddress);
    _labels = model.labels;
  }
}

class LiveClassficationService extends FoodClassificationService {
  late final IsolateService _service;

  @override
  Future<void> init() async {
    await super.init();

    _service =
        IsolateService<
          CameraImage,
          List<ClassificationResult>,
          FoodModelConfig
        >(entry: _entry);

    final model = FoodModelConfig(
      interpreterAddress: _interpreter.address,
      labels: _labels,
    );
    await _service.init(model);
  }

  @override
  Future<List<ClassificationResult>> classify(CameraImage image) async {
    return await _service.send(image);
  }

  @override
  Future<void> dispose() {
    _service.dispose();
    return super.dispose();
  }

  @pragma('vm:entry-point')
  static void _entry(InitialMessage init) async {
    IsolateService.initToken(init.token);

    final foodService = WorkerClassificationService(init.data);
    await foodService.init();

    IsolateService.buildEntry(
      init.initSend,
      onMessage: (CameraImage image) {
        debugPrint("processing from isolate");
        return foodService.classify(image);
      },
    );
  }
}

class FoodModelConfig {
  final int interpreterAddress;
  final List<String> labels;

  FoodModelConfig({required this.interpreterAddress, required this.labels});
}

class ClassificationResult {
  final String label;
  final double score;

  ClassificationResult(this.label, this.score);
  @override
  String toString() {
    return '$label - $score';
  }
}
