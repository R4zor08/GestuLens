# GestuLens

**See the Sign. Spell the Word.**

GestuLens is a CNN-based American Sign Language (ASL) alphabet recognition mobile application built with Flutter for Android.

Academic project title: *GestuLens: A CNN-Based American Sign Language Alphabet Recognition Mobile Application Using Flutter.*

## Features

- Splash → Home dashboard (no authentication)
- Live camera ASL detection UI with framing guide
- Gallery image recognition UI
- Sign-to-text builder with copy, save, and text-to-speech
- Learn ASL alphabet (A–Z educational content)
- Local recognition history (offline)
- Model performance screen (reads real evaluation JSON only)
- TensorFlow Lite inference architecture ready for a trained `.tflite` model
- Offline phrase suggestions from a local knowledge base

## Requirements

- Flutter SDK 3.47+ (Dart 3.13+)
- Android SDK (API 26+)
- Physical Android device recommended for camera testing

## Quick start

```bash
flutter pub get
flutter run
```

The app runs without a trained model. Recognition stays disabled until you add `assets/models/asl_model.tflite`.

## Project structure

```text
lib/
  app/           # MaterialApp + theme
  core/          # colors, services, shared widgets
  features/      # splash, home, live detection, image, sign-to-text, learn, history, metrics
  ml/            # TFLite inference, preprocessing, prediction models
assets/
  models/        # labels, metadata, (future) asl_model.tflite
  data/          # ASL knowledge + model_metrics.json
  asl_alphabet/  # optional reference images
  images/        # optional evaluation plots
docs/
  MODEL_INTEGRATION.md
```

## Dataset

[ASL Alphabet (Kaggle)](https://www.kaggle.com/datasets/grassknoted/asl-alphabet) — 29 classes (A–Z, SPACE, DELETE, NOTHING).

Training is performed outside Flutter (Python / TensorFlow / Kaggle). See [docs/MODEL_INTEGRATION.md](docs/MODEL_INTEGRATION.md).

## Model integration (summary)

1. Train and evaluate on Kaggle.
2. Export `asl_model.tflite`, `labels.txt`, `model_metadata.json`, `model_metrics.json`.
3. Copy into `assets/models/` and `assets/data/`.
4. Set `"model_installed": true` in metadata.
5. Restart the app and verify gallery + live predictions.

## Design

Dark Material 3 UI using the GestuLens palette (`#0B1120`, `#14B8A6`, `#38BDF8`, …).

## Strict product rules

- No login / Firebase / cloud database
- Offline-first core features
- No fabricated AI predictions or evaluation scores

## License

Academic / project use. Dataset terms remain those of the Kaggle source.
