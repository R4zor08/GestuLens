import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/app_state.dart';
import '../../core/services/history_service.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/confidence_bar.dart';
import '../../core/widgets/dashed_drop_zone.dart';
import '../../core/widgets/gl_button.dart';
import '../../core/widgets/gl_card.dart';
import '../../core/widgets/model_status_banner.dart';
import '../../core/widgets/screen_header.dart';
import '../../ml/models/prediction_result.dart';
import '../sign_to_text/sign_to_text_screen.dart';

class ImageRecognitionScreen extends StatefulWidget {
  const ImageRecognitionScreen({super.key});

  @override
  State<ImageRecognitionScreen> createState() => _ImageRecognitionScreenState();
}

class _ImageRecognitionScreenState extends State<ImageRecognitionScreen> {
  final ImagePicker _picker = ImagePicker();
  Uint8List? _imageBytes;
  PredictionResult? _result;
  bool _analyzing = false;
  String? _statusMessage;

  Future<void> _pickImage() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
        imageQuality: 92,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _result = null;
        _statusMessage =
            'Image selected. Tap Analyze Image to run recognition.';
      });
    } catch (e) {
      setState(() => _statusMessage = 'Failed to pick image: $e');
    }
  }

  bool _confidentFor(AppState appState) =>
      _result != null &&
      _result!.meetsThreshold(appState.inference.confidenceThreshold);

  Future<void> _analyze() async {
    final appState = context.read<AppState>();
    if (_imageBytes == null) return;
    if (!appState.inference.isModelAvailable) {
      setState(() {
        _result = null;
        _statusMessage = 'Recognition is not yet enabled. Place asl_model.tflite in assets/models/.';
      });
      return;
    }

    setState(() {
      _analyzing = true;
      _statusMessage = 'Running inference…';
    });

    try {
      final result = await appState.inference.predictFromBytes(_imageBytes!);
      if (!mounted) return;
      setState(() {
        _analyzing = false;
        _result = result;
        if (result == null) {
          _statusMessage =
              appState.inference.errorMessage ??
              'Inference returned no result. Try another image.';
        } else if (!result.meetsThreshold(
          appState.inference.confidenceThreshold,
        )) {
          _statusMessage =
              'Uncertain (${result.confidencePercent}). '
              'Need ≥${(appState.inference.confidenceThreshold * 100).toStringAsFixed(0)}% confidence. '
              '${AppConstants.jzLimitationNote}';
        } else {
          _statusMessage =
              'Prediction ready: ${result.displayLabel} (${result.confidencePercent}).';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _analyzing = false;
        _result = null;
        _statusMessage = 'Inference error: $e';
      });
    }
  }

  void _clear() {
    setState(() {
      _imageBytes = null;
      _result = null;
      _statusMessage = null;
    });
  }

  Future<void> _addToText() async {
    final appState = context.read<AppState>();
    final result = _result;
    if (result == null) return;
    if (!result.meetsThreshold(appState.inference.confidenceThreshold)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Confidence too low to add.')),
      );
      return;
    }
    appState.recognition.applyPrediction(result);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Applied ${result.displayLabel} to text builder.'),
      ),
    );
  }

  Future<void> _saveResult() async {
    final appState = context.read<AppState>();
    final label = _result?.displayLabel;
    if (label == null) return;
    await appState.history.save(
      text: label,
      method: RecognitionMethod.imageUpload,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Saved to history.')));
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final hasImage = _imageBytes != null;
    final isConfident = _confidentFor(appState);

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(
                title: 'Image Recognition',
                actions: [
                  IconButton(
                    tooltip: 'Sign to Text',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SignToTextScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.text_fields_rounded),
                  ),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ModelStatusBanner(
                        isAvailable: appState.inference.isModelAvailable,
                      ),
                      const SizedBox(height: 16),
                      AspectRatio(
                        aspectRatio: 1,
                        child: hasImage
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Image.memory(
                                  _imageBytes!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                ),
                              )
                            : const DashedDropZone(),
                      ),
                      const SizedBox(height: 16),
                      GlPrimaryButton(
                        label: 'Select Image',
                        icon: Icons.photo_library_outlined,
                        onPressed: _analyzing ? null : _pickImage,
                      ),
                      const SizedBox(height: 12),
                      GlPrimaryButton(
                        label: _result == null
                            ? 'Analyze Image'
                            : 'Analyze Again',
                        icon: Icons.auto_awesome,
                        onPressed: (!_analyzing && hasImage) ? _analyze : null,
                        isLoading: _analyzing,
                      ),
                      const SizedBox(height: 12),
                      GlSecondaryButton(
                        label: 'Clear Image',
                        icon: Icons.clear,
                        onPressed: _analyzing ? null : _clear,
                      ),
                      if (_statusMessage != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          _statusMessage!,
                          style: Theme.of(context).textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                      const SizedBox(height: 16),
                      GlCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Predicted Gesture',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _result == null
                                  ? '—'
                                  : (isConfident
                                        ? _result!.displayLabel
                                        : 'Uncertain'),
                              style: Theme.of(context).textTheme.displaySmall
                                  ?.copyWith(
                                    color: _result == null
                                        ? AppColors.secondaryText
                                        : (isConfident
                                              ? AppColors.primaryAccent
                                              : AppColors.warning),
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            if (_result != null && !isConfident) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Top class: ${_result!.displayLabel} '
                                '(${_result!.confidencePercent})',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                            const SizedBox(height: 16),
                            ConfidenceBar(
                              confidence: _result?.confidence ?? 0,
                              label: 'Confidence',
                            ),
                            if (_result != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Inference: ${_result!.inferenceTimeMs} ms',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (isConfident) ...[
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: GlSecondaryButton(
                                        label: 'Add to Text',
                                        icon: Icons.add,
                                        onPressed: _addToText,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: GlPrimaryButton(
                                        label: 'Save',
                                        icon: Icons.save_outlined,
                                        onPressed: _saveResult,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
