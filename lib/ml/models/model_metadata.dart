/// Describes the trained TFLite model's input/output contract.
/// Supports nested GestuLens export JSON and legacy flat keys.
class ModelMetadata {
  const ModelMetadata({
    required this.modelName,
    required this.inputHeight,
    required this.inputWidth,
    required this.inputChannels,
    required this.inputDataType,
    required this.normalize,
    required this.mean,
    required this.std,
    required this.channelOrder,
    required this.numClasses,
    required this.confidenceThreshold,
    required this.labelsPath,
    this.architecture,
    this.exportDate,
    this.normalizationInsideModel,
  });

  final String modelName;
  final int inputHeight;
  final int inputWidth;
  final int inputChannels;
  final String inputDataType;
  final bool normalize;
  final List<double> mean;
  final List<double> std;
  final String channelOrder;
  final int numClasses;
  final double confidenceThreshold;
  final String labelsPath;
  final String? architecture;
  final String? exportDate;
  final String? normalizationInsideModel;

  bool get isFloatInput => inputDataType.toLowerCase().contains('float');

  factory ModelMetadata.fromJson(Map<String, dynamic> json) {
    final input = json['input'] as Map<String, dynamic>?;
    final output = json['output'] as Map<String, dynamic>?;

    final flutterNorm = (input?['normalization_on_flutter_side'] as String?)
        ?.toLowerCase();
    final normalizeFlutter = flutterNorm == null
        ? (json['normalize'] as bool? ?? false)
        : flutterNorm != 'none';

    final height =
        input?['height'] as int? ?? json['input_height'] as int? ?? 160;
    final width = input?['width'] as int? ?? json['input_width'] as int? ?? 160;
    final channels =
        input?['channels'] as int? ?? json['input_channels'] as int? ?? 3;

    return ModelMetadata(
      modelName: json['model_name'] as String? ?? 'asl_model',
      inputHeight: height,
      inputWidth: width,
      inputChannels: channels,
      inputDataType:
          input?['dtype'] as String? ??
          json['input_data_type'] as String? ??
          'float32',
      normalize: normalizeFlutter,
      mean:
          (json['mean'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          const [0.0, 0.0, 0.0],
      std:
          (json['std'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          const [1.0, 1.0, 1.0],
      channelOrder:
          input?['color_order'] as String? ??
          json['channel_order'] as String? ??
          'RGB',
      numClasses:
          output?['class_count'] as int? ?? json['num_classes'] as int? ?? 29,
      confidenceThreshold:
          (json['confidence_threshold'] as num?)?.toDouble() ?? 0.80,
      labelsPath: json['labels_file'] != null
          ? 'assets/models/${json['labels_file']}'
          : (json['labels_path'] as String? ?? 'assets/models/labels.txt'),
      architecture: json['architecture'] as String?,
      exportDate:
          json['training_date_utc'] as String? ??
          json['export_date'] as String?,
      normalizationInsideModel: input?['normalization_inside_model'] as String?,
    );
  }

  /// Placeholder metadata used when no trained model is present.
  factory ModelMetadata.placeholder() => const ModelMetadata(
    modelName: 'asl_model (not installed)',
    inputHeight: 160,
    inputWidth: 160,
    inputChannels: 3,
    inputDataType: 'float32',
    normalize: false,
    mean: [0.0, 0.0, 0.0],
    std: [1.0, 1.0, 1.0],
    channelOrder: 'RGB',
    numClasses: 29,
    confidenceThreshold: 0.80,
    labelsPath: 'assets/models/labels.txt',
    architecture: 'Pending — MobileNetV2',
  );

  Map<String, dynamic> toJson() => {
    'model_name': modelName,
    'input_height': inputHeight,
    'input_width': inputWidth,
    'input_channels': inputChannels,
    'input_data_type': inputDataType,
    'normalize': normalize,
    'mean': mean,
    'std': std,
    'channel_order': channelOrder,
    'num_classes': numClasses,
    'confidence_threshold': confidenceThreshold,
    'labels_path': labelsPath,
    'architecture': architecture,
    'export_date': exportDate,
    'normalization_inside_model': normalizationInsideModel,
  };
}
