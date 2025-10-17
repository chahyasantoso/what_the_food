import 'package:firebase_ml_model_downloader/firebase_ml_model_downloader.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:what_the_food/core/data/service/model_info.dart';

class ClassifierModel {
  final Interpreter interpreter;
  final List<String> labels;

  late final Tensor _inputTensor;
  late final Tensor _outputTensor;
  Tensor get inputTensor => _inputTensor;
  Tensor get outputTensor => _outputTensor;

  ClassifierModel({required this.interpreter, required this.labels}) {
    _inputTensor = interpreter.getInputTensors().first;
    _outputTensor = interpreter.getOutputTensors().first;
  }

  factory ClassifierModel.fromModelInfo(ModelInfo modelInfo) {
    return ClassifierModel(
      interpreter: Interpreter.fromAddress(modelInfo.interpreterAddress),
      labels: modelInfo.labels,
    );
  }

  ModelInfo toModelInfo() => ModelInfo(
    interpreterAddress: interpreter.address,
    labels: labels,
  );

  static Future<ClassifierModel> fromAsset({
    required String modelPath,
    required String labelPath,
  }) async {
    final interpreter = await Interpreter.fromAsset(
      modelPath,
      options: _modelOptions,
    );
    return ClassifierModel(
      interpreter: interpreter,
      labels: await _loadLabels(labelPath),
    );
  }

  static Future<ClassifierModel> fromFirebase({
    required String modelName,
    required String labelPath,
  }) async {
    final firebaseDownloader = FirebaseModelDownloader.instance;
    final model = await firebaseDownloader.getModel(
      modelName,
      FirebaseModelDownloadType.localModelUpdateInBackground,
      FirebaseModelDownloadConditions(
        iosAllowsCellularAccess: true,
        iosAllowsBackgroundDownloading: false,
        androidChargingRequired: false,
        androidWifiRequired: false,
        androidDeviceIdleRequired: false,
      ),
    );

    final interpreter = Interpreter.fromFile(
      model.file,
      options: _modelOptions,
    );
    return ClassifierModel(
      interpreter: interpreter,
      labels: await _loadLabels(labelPath),
    );
  }

  static final _modelOptions = InterpreterOptions()
    ..useNnApiForAndroid = true
    ..useMetalDelegateForIOS = true;

  static Future<List<String>> _loadLabels(String labelPath) async {
    final labelTxt = await rootBundle.loadString(labelPath);
    return labelTxt.split('\n');
  }

  void dispose() => interpreter.close();
}
