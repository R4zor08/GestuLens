# GestuLens Model Integration Guide

This document explains how to train the ASL CNN on Kaggle, export artifacts, and wire them into the Flutter app.

## Dataset

- Source: [ASL Alphabet on Kaggle](https://www.kaggle.com/datasets/grassknoted/asl-alphabet)
- ~87,000 images
- **29 classes:** A–Z, SPACE, DELETE, NOTHING

## Training workflow (Kaggle / Python + TensorFlow)

1. Load the dataset and verify all 29 class folders exist.
2. Create **train / validation / held-out test** splits **without leakage** (split by file, never mix the same image across sets).
3. Train a CNN classifier (recommended starting point: fine-tuned **MobileNetV2**).
4. Evaluate **only** on the held-out test set.
5. Compute accuracy, precision, recall, and F1-score (document whether scores are macro / weighted / micro).
6. Generate a confusion matrix and classification report.
7. Save training history and plots (accuracy / loss curves).
8. Export **TensorFlow Lite** (`.tflite`) for on-device Flutter inference.
9. Export **ONNX** (`.onnx`) for academic submission / interoperability (not required inside Flutter).
10. Verify both exports against the Keras model with identical sample inputs.
11. Write `labels.txt` in the exact class-index order used by the model output tensor.
12. Write `model_metadata.json` with the true preprocessing contract.
13. Write `model_metrics.json` for the Flutter Model Performance screen.
14. Copy artifacts into the Flutter project paths below.

### Suggested notebook checklist

```text
[ ] Class count == 29
[ ] Stratified or balanced sampling documented
[ ] Test set never used for tuning
[ ] TFLite conversion + quantization notes
[ ] ONNX export verified
[ ] labels.txt order matches softmax index 0..N-1
[ ] Metadata input size matches the exported model
[ ] Metrics JSON filled only with real test numbers
```

## Files to place in Flutter

| Artifact | Destination |
|----------|-------------|
| `asl_model.tflite` | `assets/models/asl_model.tflite` |
| `labels.txt` | `assets/models/labels.txt` |
| `model_metadata.json` | `assets/models/model_metadata.json` |
| `model_metrics.json` | `assets/data/model_metrics.json` |
| Evaluation plots | `assets/images/` (optional) |
| ASL reference images | `assets/asl_alphabet/` (optional) |

Update `pubspec.yaml` assets if you add nested folders that are not already covered.

## `model_metadata.json` contract

```json
{
  "model_installed": true,
  "model_name": "asl_mobilenetv2",
  "architecture": "MobileNetV2 fine-tuned",
  "input_height": 224,
  "input_width": 224,
  "input_channels": 3,
  "input_data_type": "float32",
  "normalize": true,
  "mean": [0.0, 0.0, 0.0],
  "std": [255.0, 255.0, 255.0],
  "channel_order": "RGB",
  "num_classes": 29,
  "confidence_threshold": 0.80,
  "labels_path": "assets/models/labels.txt",
  "export_date": "YYYY-MM-DD"
}
```

**Important:** Do not assume 200×200 or 224×224. Read the trained model’s actual input shape and write it here. Flutter preprocessing reads these fields at runtime.

## `labels.txt` format

One label per line, matching output index order:

```text
A
B
...
Z
SPACE
DELETE
NOTHING
```

## `model_metrics.json` example (after real evaluation)

```json
{
  "evaluated": true,
  "model_name": "asl_mobilenetv2",
  "architecture": "MobileNetV2 fine-tuned",
  "dataset": "ASL Alphabet (Kaggle — grassknoted/asl-alphabet)",
  "num_classes": 29,
  "training_date": "YYYY-MM-DD",
  "average_type": "macro",
  "metrics": {
    "accuracy": 0.0,
    "precision": 0.0,
    "recall": 0.0,
    "f1_score": 0.0
  },
  "export_formats": [".tflite", ".onnx"],
  "confusion_matrix_asset": "assets/images/confusion_matrix.png",
  "accuracy_curve_asset": "assets/images/accuracy_curves.png",
  "loss_curve_asset": "assets/images/loss_curves.png"
}
```

Replace `0.0` with actual test-set values. Until then, keep `"evaluated": false` so the UI shows **Not evaluated yet**.

## Flutter integration points

- Loader / inference: `lib/ml/services/asl_inference_service.dart`
- Preprocessing: `lib/ml/services/image_preprocessing_service.dart`
- Live stabilization: `lib/ml/services/recognition_controller.dart`
- Live camera UI: `lib/features/live_detection/`
- Gallery UI: `lib/features/image_recognition/`
- Metrics UI: `lib/features/model_performance/`

After copying the `.tflite` file:

1. Set `"model_installed": true` in metadata.
2. Run `flutter pub get`.
3. Perform a full restart (not only hot reload) so assets reload.
4. Test with gallery images from the held-out set first, then live camera.
5. Tune `confidence_threshold` if needed (default 0.80).

## Runtime behavior without a model

The app launches and navigates normally. Camera preview, gallery pick, TTS, history, and Learn ASL remain usable. Recognition panels show:

> AI Model Not Available — Train and integrate your CNN model to enable recognition.

No fabricated predictions or confidence scores are displayed.
