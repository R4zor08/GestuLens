/// Result of a single ASL inference run.
class PredictionResult {
  const PredictionResult({
    required this.label,
    required this.confidence,
    required this.inferenceTimeMs,
    required this.timestamp,
    this.allScores = const {},
  });

  final String label;
  final double confidence;
  final int inferenceTimeMs;
  final DateTime timestamp;
  final Map<String, double> allScores;

  bool meetsThreshold(double threshold) => confidence >= threshold;

  String get _normalized => label.trim().toLowerCase();

  bool get isLetter {
    final upper = label.trim().toUpperCase();
    return upper.length == 1 &&
        upper.codeUnitAt(0) >= 65 &&
        upper.codeUnitAt(0) <= 90;
  }

  bool get isSpace => _normalized == 'space';

  bool get isDelete =>
      _normalized == 'del' ||
      _normalized == 'delete' ||
      _normalized == 'backspace';

  bool get isNothing => _normalized == 'nothing';

  String get displayLabel {
    if (isSpace) return 'SPACE';
    if (isDelete) return 'DELETE';
    if (isNothing) return 'NOTHING';
    if (isLetter) return label.trim().toUpperCase();
    return label;
  }

  String get confidencePercent => '${(confidence * 100).toStringAsFixed(1)}%';

  @override
  String toString() =>
      'PredictionResult(label: $label, confidence: $confidencePercent, '
      'inferenceMs: $inferenceTimeMs)';
}
