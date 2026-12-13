import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_constants.dart';
import '../models/model_metadata.dart';
import '../models/prediction_result.dart';
import 'image_preprocessing_service.dart';

/// Web stub — TensorFlow Lite (dart:ffi) is not available in browsers.
/// UI, gallery, history, and Learn ASL still work; recognition stays disabled.
class AslInferenceService {
  AslInferenceService({ImagePreprocessingService? preprocessing})
    : _preprocessing = preprocessing ?? ImagePreprocessingService();

  // Keep field so the constructor signature matches the IO implementation.
  // ignore: unused_field
  final ImagePreprocessingService _preprocessing;

  ModelMetadata _metadata = ModelMetadata.placeholder();
  List<String> _labels = List.from(AppConstants.aslClasses);
  bool _initialized = false;
  final String _errorMessage =
      'On-device TFLite inference is not supported in the browser. '
      'Use Android or Windows desktop for model recognition.';

  bool get isInitialized => _initialized;
  bool get isModelAvailable => false;
  String? get errorMessage => _errorMessage;
  ModelMetadata get metadata => _metadata;
  List<String> get labels => List.unmodifiable(_labels);
  double get confidenceThreshold => _metadata.confidenceThreshold;

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      final raw = await rootBundle.loadString(AppConstants.metadataAssetPath);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      if (json['model_installed'] != false) {
        _metadata = ModelMetadata.fromJson(json);
      }
    } catch (_) {
      _metadata = ModelMetadata.placeholder();
    }
    try {
      final raw = await rootBundle.loadString(AppConstants.labelsAssetPath);
      final lines = raw
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();
      if (lines.isNotEmpty) _labels = lines;
    } catch (_) {}
    _initialized = true;
  }

  Future<PredictionResult?> predictFromBytes(Uint8List imageBytes) async =>
      null;

  Future<PredictionResult?> predictFromTensor(Float32List tensor) async => null;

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
    );
  }

  void dispose() {
    _initialized = false;
  }
}
