/// Application-wide constants for GestuLens.
abstract final class AppConstants {
  static const String appName = 'GestuLens';
  static const String tagline = 'See the Sign. Spell the Word.';
  static const String projectTitle =
      'GestuLens: A CNN-Based American Sign Language Alphabet Recognition '
      'Mobile Application Using Flutter';

  static const String modelAssetPath = 'assets/models/asl_model.tflite';
  static const String labelsAssetPath = 'assets/models/labels.txt';
  static const String metadataAssetPath = 'assets/models/model_metadata.json';
  static const String metricsAssetPath = 'assets/data/model_metrics.json';
  static const String knowledgeAssetPath = 'assets/data/asl_knowledge.json';

  /// Default confidence threshold (80%). Adjustable after model evaluation.
  static const double defaultConfidenceThreshold = 0.80;

  /// Minimum milliseconds between consecutive inference runs.
  static const int frameThrottleMs = 250;

  /// Consecutive matching frames required before a prediction is "stable".
  static const int stabilityFrameCount = 3;

  /// Cooldown after auto-inserting a letter (ms).
  static const int autoInsertCooldownMs = 1200;

  /// Default class order matching trained model labels.txt.
  static const List<String> aslClasses = [
    'A',
    'B',
    'C',
    'D',
    'E',
    'F',
    'G',
    'H',
    'I',
    'J',
    'K',
    'L',
    'M',
    'N',
    'O',
    'P',
    'Q',
    'R',
    'S',
    'T',
    'U',
    'V',
    'W',
    'X',
    'Y',
    'Z',
    'del',
    'nothing',
    'space',
  ];

  static const String modelUnavailableMessage =
      'AI Model Not Available — Train and integrate your CNN model to enable recognition.';

  static const String jzLimitationNote =
      'J and Z involve motion; this static CNN may misclassify them.';
}
