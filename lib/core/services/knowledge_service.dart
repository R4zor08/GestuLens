import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../constants/app_constants.dart';

class AslLetterInfo {
  const AslLetterInfo({
    required this.letter,
    required this.description,
    required this.practiceTip,
    this.involvesMotion = false,
    this.imageAsset,
  });

  final String letter;
  final String description;
  final String practiceTip;
  final bool involvesMotion;
  final String? imageAsset;

  factory AslLetterInfo.fromJson(Map<String, dynamic> json) {
    return AslLetterInfo(
      letter: json['letter'] as String,
      description: json['description'] as String,
      practiceTip: json['practice_tip'] as String? ?? '',
      involvesMotion: json['involves_motion'] as bool? ?? false,
      imageAsset: json['image_asset'] as String?,
    );
  }
}

class PhraseSuggestion {
  const PhraseSuggestion({
    required this.match,
    required this.suggestion,
    required this.explanation,
  });

  final String match;
  final String suggestion;
  final String explanation;

  factory PhraseSuggestion.fromJson(Map<String, dynamic> json) {
    return PhraseSuggestion(
      match: (json['match'] as String).toUpperCase(),
      suggestion: json['suggestion'] as String,
      explanation: json['explanation'] as String,
    );
  }
}

/// Offline pre-answered ASL knowledge base for educational interpretation.
/// Designed to be replaceable later by an on-device language model.
class KnowledgeService {
  List<AslLetterInfo> _letters = [];
  List<PhraseSuggestion> _phrases = [];
  List<String> _tips = [];
  bool _loaded = false;

  bool get isLoaded => _loaded;
  List<AslLetterInfo> get letters => List.unmodifiable(_letters);
  List<String> get tips => List.unmodifiable(_tips);

  Future<void> load() async {
    try {
      final raw = await rootBundle.loadString(AppConstants.knowledgeAssetPath);
      final json = jsonDecode(raw) as Map<String, dynamic>;

      _letters = (json['letters'] as List<dynamic>)
          .map((e) => AslLetterInfo.fromJson(e as Map<String, dynamic>))
          .toList();

      _phrases = (json['phrases'] as List<dynamic>? ?? [])
          .map((e) => PhraseSuggestion.fromJson(e as Map<String, dynamic>))
          .toList();

      _tips = (json['tips'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList();

      _loaded = true;
    } catch (e) {
      debugPrint('KnowledgeService load error: $e');
      _letters = _fallbackLetters();
      _loaded = true;
    }
  }

  AslLetterInfo? getLetter(String letter) {
    final key = letter.toUpperCase();
    try {
      return _letters.firstWhere((l) => l.letter == key);
    } catch (_) {
      return null;
    }
  }

  /// Returns a suggestion only when the recognized text exactly matches
  /// a predefined entry. Does not invent free-form translations.
  PhraseSuggestion? suggestForText(String text) {
    final normalized = text.trim().toUpperCase().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );
    if (normalized.isEmpty) return null;
    try {
      return _phrases.firstWhere((p) => p.match == normalized);
    } catch (_) {
      return null;
    }
  }

  List<AslLetterInfo> _fallbackLetters() {
    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    return alphabet.split('').map((l) {
      final motion = l == 'J' || l == 'Z';
      return AslLetterInfo(
        letter: l,
        description: motion
            ? 'ASL letter $l involves hand motion. Static-image recognition may be unreliable.'
            : 'ASL handshape for the letter $l.',
        practiceTip: 'Hold the handshape steady in good lighting, palm facing the camera.',
        involvesMotion: motion,
      );
    }).toList();
  }
}
