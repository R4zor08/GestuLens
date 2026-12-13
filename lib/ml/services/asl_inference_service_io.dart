import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../models/model_metadata.dart';
import '../models/prediction_result.dart';
import 'image_preprocessing_service.dart';

/// Loads the TFLite ASL model and runs inference for camera and gallery inputs.
///
/// When the `.tflite` asset is missing, [isModelAvailable] is false and
/// prediction methods return null — the UI must show the model-unavailable state.
class AslInferenceService {
  AslInferenceService({ImagePreprocessingService? preprocessing})
    : _preprocessing = preprocessing ?? ImagePreprocessingService();

  final ImagePreprocessingService _preprocessing;

  Interpreter? _interpreter;
  ModelMetadata _metadata = ModelMetadata.placeholder();
  List<String> _labels = List.from(AppConstants.aslClasses);
  bool _initialized = false;
  bool _modelAvailable = false;
  String? _errorMessage;

  bool get isInitialized => _initialized;
  bool get isModelAvailable => _modelAvailable;
  String? get errorMessage => _errorMessage;
  ModelMetadata get metadata => _metadata;
  List<String> get labels => List.unmodifiable(_labels);
  double get confidenceThreshold => _metadata.confidenceThreshold;

  /// Attempt to load metadata, labels, and the TFLite interpreter.
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      await _loadMetadata();
      await _loadLabels();
      await _loadInterpreter();
      _validateConfiguration();
      _modelAvailable = _interpreter != null;
      _errorMessage = _modelAvailable
          ? null
          : AppConstants.modelUnavailableMessage;
    } catch (e, st) {
      debugPrint('AslInferenceService init error: $e\n$st');
      _modelAvailable = false;
      _errorMessage =
          'Model load failed: $e. Place asl_model.tflite in assets/models/.';
    } finally {
      _initialized = true;
    }
  }

  Future<void> _loadMetadata() async {
    try {
      final raw = await rootBundle.loadString(AppConstants.metadataAssetPath);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      // Legacy placeholder exports used model_installed: false.
      if (json['model_installed'] == false) {
        _metadata = ModelMetadata.placeholder();
        return;
      }
      _metadata = ModelMetadata.fromJson(json);
    } catch (_) {
      _metadata = ModelMetadata.placeholder();
    }
  }

  Future<void> _loadLabels() async {
    try {
      final raw = await rootBundle.loadString(AppConstants.labelsAssetPath);
      final lines = raw
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();
      if (lines.isNotEmpty) {
        _labels = lines;
      }
    } catch (_) {
      _labels = List.from(AppConstants.aslClasses);
    }
  }

  Future<void> _loadInterpreter() async {
    try {
      await rootBundle.load(AppConstants.modelAssetPath);
      _interpreter = await Interpreter.fromAsset(AppConstants.modelAssetPath);
    } catch (e) {
      debugPrint('TFLite model not found or invalid: $e');
      _interpreter = null;
    }
  }

  void _validateConfiguration() {
    if (_interpreter == null) return;

    final inputTensors = _interpreter!.getInputTensors();
    final outputTensors = _interpreter!.getOutputTensors();

    if (inputTensors.isEmpty || outputTensors.isEmpty) {
      throw StateError('Model has no input/output tensors.');
    }

    final outShape = outputTensors.first.shape;
    final predictedClasses = outShape.isNotEmpty ? outShape.last : 0;

    if (predictedClasses > 0 && predictedClasses != _labels.length) {
      throw StateError(
        'Label count (${_labels.length}) does not match model output '
        'classes ($predictedClasses).',
      );
    }

    if (_metadata.numClasses != _labels.length) {
      debugPrint(
        'Warning: metadata.numClasses (${_metadata.numClasses}) != '
        'labels (${_labels.length}). Using labels length.',
      );
    }
  }

  /// Run inference on raw image bytes (gallery upload).
  Future<PredictionResult?> predictFromBytes(Uint8List imageBytes) async {
    if (!_modelAvailable || _interpreter == null) return null;

    final tensor = _preprocessing.preprocessBytes(imageBytes, _metadata);
    if (tensor == null) {
      _errorMessage = 'Unable to decode the selected image.';
      return null;
    }
    return _runInference(tensor);
  }

  /// Run inference on a preprocessed float tensor.
  Future<PredictionResult?> predictFromTensor(Float32List tensor) async {
    if (!_modelAvailable || _interpreter == null) return null;
    return _runInference(tensor);
  }

  PredictionResult? _runInference(Float32List input) {
    final stopwatch = Stopwatch()..start();
    try {
      final expectedSize =
          _metadata.inputHeight *
          _metadata.inputWidth *
          _metadata.inputChannels;
      if (input.length != expectedSize) {
        throw StateError(
          'Input tensor size ${input.length} != expected $expectedSize',
        );
      }

      // Nested list shaped [1, H, W, C] — compatible with tflite_flutter run().
      final inputNested = [
        List.generate(
          _metadata.inputHeight,
          (y) => List.generate(
            _metadata.inputWidth,
            (x) => List.generate(
              _metadata.inputChannels,
              (c) =>
                  input[(y * _metadata.inputWidth + x) *
                          _metadata.inputChannels +
                      c],
            ),
          ),
        ),
      ];

      final outputNested = [List<double>.filled(_labels.length, 0.0)];

      _interpreter!.run(inputNested, outputNested);

      final scores = outputNested[0];
      var maxIdx = 0;
      var maxScore = scores[0];
      final scoreMap = <String, double>{};

      for (var i = 0; i < scores.length && i < _labels.length; i++) {
        scoreMap[_labels[i]] = scores[i];
        if (scores[i] > maxScore) {
          maxScore = scores[i];
          maxIdx = i;
        }
      }

      stopwatch.stop();
      return PredictionResult(
        label: _labels[maxIdx],
        confidence: maxScore,
        inferenceTimeMs: stopwatch.elapsedMilliseconds,
        timestamp: DateTime.now(),
        allScores: scoreMap,
      );
    } catch (e, st) {
      debugPrint('Inference error: $e\n$st');
      _errorMessage = 'Inference failed: $e';
      return null;
    }
  }

  void updateConfidenceThreshold(double value) {
    _metadata = ModelMetadata(
      modelName: _metadata.modelName,
      inputHeight: _metadata.inputHeight,
      inputWidth: _metadata.inputWidth,
      inputChannels: _metadata.inputChannels,
      inputDataType: _metadata.inputDataType,
      normalize: _metadata.normalize,
      mean: _metadata.mean,
      std: _metadata.std,
      channelOrder: _metadata.channelOrder,
      numClasses: _metadata.numClasses,
      confidenceThreshold: value.clamp(0.0, 1.0),
      labelsPath: _metadata.labelsPath,
      architecture: _metadata.architecture,
      exportDate: _metadata.exportDate,
      normalizationInsideModel: _metadata.normalizationInsideModel,
    );
  }

  /// Validate input tensor shape against metadata (debug helper / tests).
  bool get hasValidInputContract =>
      _metadata.inputHeight > 0 &&
      _metadata.inputWidth > 0 &&
      _metadata.inputChannels == 3 &&
      !_metadata.normalize;

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _initialized = false;
    _modelAvailable = false;
  }
}
