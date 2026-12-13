import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestulens/ml/models/model_metadata.dart';
import 'package:gestulens/ml/models/prediction_result.dart';
import 'package:gestulens/ml/services/image_preprocessing_service.dart';
import 'package:image/image.dart' as img;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ModelMetadata nested schema', () {
    test('parses 160×160 with Flutter normalize false', () {
      final json = jsonDecode('''
{
  "model_name": "GestuLens MobileNetV2",
  "input": {
    "width": 160,
    "height": 160,
    "channels": 3,
    "dtype": "float32",
    "color_order": "RGB",
    "normalization_on_flutter_side": "none",
    "normalization_inside_model": "x / 127.5 - 1"
  },
  "output": { "class_count": 29 },
  "confidence_threshold": 0.8,
  "architecture": "MobileNetV2",
  "training_date_utc": "2026-11-18T20:57:14+00:00",
  "labels_file": "labels.txt"
}
''') as Map<String, dynamic>;

      final meta = ModelMetadata.fromJson(json);
      expect(meta.inputHeight, 160);
      expect(meta.inputWidth, 160);
      expect(meta.inputChannels, 3);
      expect(meta.normalize, isFalse);
      expect(meta.numClasses, 29);
      expect(meta.confidenceThreshold, 0.8);
      expect(meta.architecture, 'MobileNetV2');
      expect(meta.labelsPath, 'assets/models/labels.txt');
    });

    test('flat legacy keys still parse', () {
      final meta = ModelMetadata.fromJson({
        'input_height': 224,
        'input_width': 224,
        'normalize': true,
        'num_classes': 29,
        'confidence_threshold': 0.7,
      });
      expect(meta.inputHeight, 224);
      expect(meta.normalize, isTrue);
      expect(meta.confidenceThreshold, 0.7);
    });
  });

  group('labels order', () {
    test('asset labels end with del, nothing, space', () async {
      final raw = await rootBundle.loadString('assets/models/labels.txt');
      final labels = raw
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();
      expect(labels.length, 29);
      expect(labels.sublist(0, 26), [
        for (var i = 0; i < 26; i++) String.fromCharCode(65 + i),
      ]);
      expect(labels[26], 'del');
      expect(labels[27], 'nothing');
      expect(labels[28], 'space');
    });
  });

  group('ImagePreprocessingService', () {
    test('buffer length is 160*160*3 and values stay 0–255', () {
      final image = img.Image(width: 32, height: 32);
      img.fill(image, color: img.ColorRgb8(10, 20, 30));
      final bytes = Uint8List.fromList(img.encodePng(image));

      final meta = ModelMetadata.placeholder();
      expect(meta.normalize, isFalse);

      final tensor = ImagePreprocessingService().preprocessBytes(bytes, meta);
      expect(tensor, isNotNull);
      expect(tensor!.length, 160 * 160 * 3);
      expect(tensor.every((v) => v >= 0 && v <= 255), isTrue);
      // Solid fill should stay near (10,20,30) after resize.
      expect(tensor[0], closeTo(10, 2));
      expect(tensor[1], closeTo(20, 2));
      expect(tensor[2], closeTo(30, 2));
    });
  });

  group('PredictionResult special labels', () {
    PredictionResult make(String label) => PredictionResult(
      label: label,
      confidence: 0.95,
      inferenceTimeMs: 1,
      timestamp: DateTime(2026),
    );

    test('space / del / nothing helpers', () {
      expect(make('space').isSpace, isTrue);
      expect(make('SPACE').displayLabel, 'SPACE');
      expect(make('del').isDelete, isTrue);
      expect(make('DELETE').isDelete, isTrue);
      expect(make('del').displayLabel, 'DELETE');
      expect(make('nothing').isNothing, isTrue);
      expect(make('nothing').displayLabel, 'NOTHING');
      expect(make('A').isLetter, isTrue);
      expect(make('A').displayLabel, 'A');
    });

    test('threshold gate', () {
      final low = PredictionResult(
        label: 'A',
        confidence: 0.5,
        inferenceTimeMs: 1,
        timestamp: DateTime(2026),
      );
      expect(low.meetsThreshold(0.8), isFalse);
      expect(make('A').meetsThreshold(0.8), isTrue);
    });
  });
}
