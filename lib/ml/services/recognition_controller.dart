import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../models/prediction_result.dart';

/// Stabilizes live predictions and manages letter insertion into built text.
///
/// Prevents the same class from being inserted on every camera frame via
/// stability windows, cooldowns, and an optional manual "Add Letter" flow.
class RecognitionController extends ChangeNotifier {
  RecognitionController({
    this._confidenceThreshold = AppConstants.defaultConfidenceThreshold,
    this.stabilityRequired = AppConstants.stabilityFrameCount,
    this.autoCooldownMs = AppConstants.autoInsertCooldownMs,
  });

  final int stabilityRequired;
  final int autoCooldownMs;

  double _confidenceThreshold;
  PredictionResult? _latest;
  PredictionResult? _stable;
  String? _pendingLabel;
  int _pendingCount = 0;
  String _builtText = '';
  bool _autoInsert = false;
  DateTime? _lastAutoInsertAt;
  String? _lastInsertedLabel;
  String _status = 'Idle';

  double get confidenceThreshold => _confidenceThreshold;
  PredictionResult? get latestPrediction => _latest;
  PredictionResult? get stablePrediction => _stable;
  String get builtText => _builtText;
  bool get autoInsertEnabled => _autoInsert;
  String get status => _status;
  bool get canAddLetter =>
      _stable != null &&
      _stable!.meetsThreshold(_confidenceThreshold) &&
      !_stable!.isNothing;

  void setConfidenceThreshold(double value) {
    _confidenceThreshold = value.clamp(0.0, 1.0);
    notifyListeners();
  }

  void setAutoInsert(bool enabled) {
    _autoInsert = enabled;
    notifyListeners();
  }

  void setBuiltText(String text) {
    _builtText = text;
    notifyListeners();
  }

  /// Feed a raw prediction from the inference pipeline.
  void onPrediction(PredictionResult? result) {
    if (result == null) {
      _status = 'No prediction';
      notifyListeners();
      return;
    }

    _latest = result;

    if (!result.meetsThreshold(_confidenceThreshold)) {
      _status = 'Low confidence (${result.confidencePercent})';
      _resetStability();
      notifyListeners();
      return;
    }

    if (result.isNothing) {
      _status = 'No hand detected';
      _resetStability();
      _stable = result;
      notifyListeners();
      return;
    }

    if (result.label == _pendingLabel) {
      _pendingCount++;
    } else {
      _pendingLabel = result.label;
      _pendingCount = 1;
    }

    if (_pendingCount >= stabilityRequired) {
      _stable = result;
      _status = 'Stable: ${result.displayLabel}';
      if (_autoInsert) {
        _tryAutoInsert(result);
      }
    } else {
      _status = 'Stabilizing… ($_pendingCount/$stabilityRequired)';
    }

    notifyListeners();
  }

  void _tryAutoInsert(PredictionResult result) {
    final now = DateTime.now();
    if (_lastAutoInsertAt != null &&
        now.difference(_lastAutoInsertAt!).inMilliseconds < autoCooldownMs) {
      return;
    }
    // Require a different gesture (or re-arm after cooldown) before re-insert.
    if (_lastInsertedLabel == result.label &&
        _lastAutoInsertAt != null &&
        now.difference(_lastAutoInsertAt!).inMilliseconds <
            autoCooldownMs * 2) {
      return;
    }
    applyPrediction(result);
    _lastAutoInsertAt = now;
    _lastInsertedLabel = result.label;
    _resetStability();
  }

  /// Manually append the current stable prediction to the built text.
  bool addStableLetter() {
    if (!canAddLetter || _stable == null) return false;
    applyPrediction(_stable!);
    _lastInsertedLabel = _stable!.label;
    _lastAutoInsertAt = DateTime.now();
    _resetStability();
    notifyListeners();
    return true;
  }

  void applyPrediction(PredictionResult result) {
    if (result.isNothing) return;
    if (result.isSpace) {
      _builtText = '$_builtText ';
    } else if (result.isDelete) {
      if (_builtText.isNotEmpty) {
        _builtText = _builtText.substring(0, _builtText.length - 1);
      }
    } else if (result.isLetter) {
      _builtText = '$_builtText${result.label.toUpperCase()}';
    } else {
      // Non-standard label — append as-is if alphanumeric.
      final clean = result.label.replaceAll(RegExp(r'[^A-Za-z]'), '');
      if (clean.isNotEmpty) {
        _builtText = '$_builtText${clean.toUpperCase()}';
      }
    }
    notifyListeners();
  }

  void addSpace() {
    _builtText = '$_builtText ';
    notifyListeners();
  }

  void deleteLast() {
    if (_builtText.isNotEmpty) {
      _builtText = _builtText.substring(0, _builtText.length - 1);
      notifyListeners();
    }
  }

  void clearText() {
    _builtText = '';
    notifyListeners();
  }

  void resetPredictions() {
    _latest = null;
    _stable = null;
    _resetStability();
    _status = 'Idle';
    notifyListeners();
  }

  void _resetStability() {
    _pendingLabel = null;
    _pendingCount = 0;
  }
}
