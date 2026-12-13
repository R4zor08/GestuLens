import 'package:flutter/foundation.dart';

import '../../ml/services/asl_inference_service.dart';
import '../../ml/services/recognition_controller.dart';
import 'history_service.dart';
import 'knowledge_service.dart';
import 'tts_service.dart';

/// Root application state shared across features via Provider.
class AppState extends ChangeNotifier {
  AppState({
    AslInferenceService? inferenceService,
    HistoryService? historyService,
    KnowledgeService? knowledgeService,
    TtsService? ttsService,
    RecognitionController? recognitionController,
  }) : inference = inferenceService ?? AslInferenceService(),
       history = historyService ?? HistoryService(),
       knowledge = knowledgeService ?? KnowledgeService(),
       tts = ttsService ?? TtsService(),
       recognition = recognitionController ?? RecognitionController();

  final AslInferenceService inference;
  final HistoryService history;
  final KnowledgeService knowledge;
  final TtsService tts;
  final RecognitionController recognition;

  bool _ready = false;
  bool get isReady => _ready;

  Future<void> initialize() async {
    history.addListener(notifyListeners);
    recognition.addListener(notifyListeners);

    await Future.wait([
      inference.initialize(),
      history.load(),
      knowledge.load(),
    ]);
    recognition.setConfidenceThreshold(inference.confidenceThreshold);
    _ready = true;
    notifyListeners();
  }

  @override
  void dispose() {
    history.removeListener(notifyListeners);
    recognition.removeListener(notifyListeners);
    inference.dispose();
    tts.dispose();
    recognition.dispose();
    history.dispose();
    super.dispose();
  }
}
