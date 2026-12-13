import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum RecognitionMethod { camera, imageUpload, manual }

class HistoryEntry {
  HistoryEntry({
    required this.id,
    required this.text,
    required this.createdAt,
    this.method = RecognitionMethod.manual,
  });

  final String id;
  final String text;
  final DateTime createdAt;
  final RecognitionMethod method;

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'createdAt': createdAt.toIso8601String(),
    'method': method.name,
  };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      id: json['id'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      method: RecognitionMethod.values.firstWhere(
        (m) => m.name == json['method'],
        orElse: () => RecognitionMethod.manual,
      ),
    );
  }

  String get methodLabel {
    switch (method) {
      case RecognitionMethod.camera:
        return 'Live Camera';
      case RecognitionMethod.imageUpload:
        return 'Image Upload';
      case RecognitionMethod.manual:
        return 'Manual';
    }
  }
}

/// Local recognition history using SharedPreferences (offline, no account).
class HistoryService extends ChangeNotifier {
  static const _storageKey = 'gestulens_recognition_history';

  List<HistoryEntry> _entries = [];
  bool _loaded = false;

  List<HistoryEntry> get entries => List.unmodifiable(_entries);
  bool get isLoaded => _loaded;
  bool get isEmpty => _entries.isEmpty;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      final list = jsonDecode(raw) as List<dynamic>;
      _entries =
          list
              .map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>))
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_entries.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<HistoryEntry> save({
    required String text,
    RecognitionMethod method = RecognitionMethod.manual,
  }) async {
    final entry = HistoryEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text.trim(),
      createdAt: DateTime.now(),
      method: method,
    );
    _entries.insert(0, entry);
    await _persist();
    notifyListeners();
    return entry;
  }

  Future<void> delete(String id) async {
    _entries.removeWhere((e) => e.id == id);
    await _persist();
    notifyListeners();
  }

  Future<void> clearAll() async {
    _entries.clear();
    await _persist();
    notifyListeners();
  }

  HistoryEntry? getById(String id) {
    try {
      return _entries.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }
}
