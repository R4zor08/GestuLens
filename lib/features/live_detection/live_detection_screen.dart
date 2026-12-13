import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/app_state.dart';
import '../../core/services/camera_service.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/gl_button.dart';
import '../../core/widgets/model_status_banner.dart';
import '../../core/widgets/screen_header.dart';
import '../../ml/services/image_preprocessing_service.dart';
import '../image_recognition/image_recognition_screen.dart';
import '../sign_to_text/sign_to_text_screen.dart';

class LiveDetectionScreen extends StatefulWidget {
  const LiveDetectionScreen({super.key});

  @override
  State<LiveDetectionScreen> createState() => _LiveDetectionScreenState();
}

class _LiveDetectionScreenState extends State<LiveDetectionScreen> {
  final CameraService _camera = CameraService();
  final ImagePreprocessingService _preprocessing = ImagePreprocessingService();
  bool _busy = false;
  bool _detectionActive = false;
  AppState? _appState;

  @override
  void initState() {
    super.initState();
    _camera.addListener(_onCameraChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _camera.initialize();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _appState = context.read<AppState>();
  }

  void _onCameraChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _camera.removeListener(_onCameraChanged);
    unawaited(_camera.disposeController());
    _appState?.recognition.resetPredictions();
    super.dispose();
  }

  Future<void> _toggleDetection() async {
    final appState = context.read<AppState>();

    if (_camera.isUnsupported) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Camera unavailable. Use Upload Image instead.'),
        ),
      );
      return;
    }

    if (_detectionActive) {
      await _camera.stopImageStream();
      setState(() => _detectionActive = false);
      appState.recognition.resetPredictions();
      return;
    }

    if (!_camera.isInitialized) {
      await _camera.initialize();
      if (!_camera.isInitialized) return;
    }

    if (!appState.inference.isModelAvailable) {
      setState(() => _detectionActive = true);
      return;
    }

    await _camera.startImageStream(
      (image) => _processFrame(image, appState),
      throttleMs: AppConstants.frameThrottleMs,
    );
    setState(() => _detectionActive = true);
  }

  Future<void> _processFrame(CameraImage image, AppState appState) async {
    if (_busy || !mounted || !_detectionActive) return;
    if (!appState.inference.isModelAvailable) return;

    _busy = true;
    try {
      final sensorOrientation =
          _camera.controller?.description.sensorOrientation ?? 0;
      final tensor = _preprocessing.preprocessCameraImage(
        image,
        appState.inference.metadata,
        rotationDegrees: sensorOrientation,
      );
      if (tensor == null) return;
      final result = await appState.inference.predictFromTensor(tensor);
      if (!mounted) return;
      appState.recognition.onPrediction(result);
    } finally {
      _busy = false;
    }
  }

  Future<void> _switchCamera() async {
    if (_camera.isUnsupported) return;
    final wasActive = _detectionActive;
    if (wasActive) {
      await _camera.stopImageStream();
      setState(() => _detectionActive = false);
    }
    await _camera.switchCamera();
    if (wasActive) await _toggleDetection();
  }

  void _openUpload() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ImageRecognitionScreen()));
  }

  void _openSignToText() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const SignToTextScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final recognition = appState.recognition;
    final prediction =
        recognition.stablePrediction ?? recognition.latestPrediction;
    final threshold = appState.inference.confidenceThreshold;
    final confident =
        prediction != null &&
        prediction.meetsThreshold(threshold) &&
        !prediction.isNothing;
    final statusText = !appState.inference.isModelAvailable
        ? null
        : (!confident
              ? (prediction == null
                    ? 'Looking for a hand…'
                    : 'Uncertain (${prediction.confidencePercent})')
              : '${prediction.displayLabel}  ${prediction.confidencePercent}');

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Live Detection'),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _buildPreview(),
                        if (!_camera.isUnsupported && _camera.isInitialized)
                          const IgnorePointer(
                            child: CustomPaint(painter: _HandGuidePainter()),
                          ),
                        if (!_camera.isUnsupported)
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Row(
                              children: [
                                _OverlayIconButton(
                                  icon: _camera.isTorchOn
                                      ? Icons.flash_on_rounded
                                      : Icons.flash_off_rounded,
                                  onTap: _camera.toggleTorch,
                                ),
                                const SizedBox(width: 8),
                                if (_camera.hasMultipleCameras)
                                  _OverlayIconButton(
                                    icon: Icons.cameraswitch_rounded,
                                    onTap: _switchCamera,
                                  ),
                              ],
                            ),
                          ),
                        if (!_camera.isUnsupported &&
                            appState.inference.isModelAvailable &&
                            statusText != null)
                          Positioned(
                            top: 12,
                            left: 12,
                            right: 88,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.overlay,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                statusText,
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      color: confident
                                          ? AppColors.primaryAccent
                                          : AppColors.warning,
                                    ),
                              ),
                            ),
                          ),
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: 96,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ModelStatusBanner(
                                isAvailable:
                                    appState.inference.isModelAvailable,
                                compact: true,
                              ),
                              if (appState.inference.isModelAvailable) ...[
                                const SizedBox(height: 8),
                                Text(
                                  AppConstants.jzLimitationNote,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: AppColors.secondaryText,
                                        fontSize: 11,
                                      ),
                                ),
                              ],
                              if (recognition.canAddLetter) ...[
                                const SizedBox(height: 10),
                                GlPrimaryButton(
                                  label:
                                      'Add Letter (${recognition.stablePrediction!.displayLabel})',
                                  icon: Icons.add,
                                  onPressed: () {
                                    final label = recognition
                                        .stablePrediction!
                                        .displayLabel;
                                    recognition.addStableLetter();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Added $label'),
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                        Positioned(
                          bottom: 18,
                          left: 24,
                          right: 24,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _SideControl(
                                icon: Icons.photo_library_outlined,
                                onTap: _openUpload,
                              ),
                              _DetectFab(
                                active: _detectionActive,
                                loading: _camera.isInitializing,
                                onPressed: _toggleDetection,
                              ),
                              _SideControl(
                                icon: Icons.text_fields_rounded,
                                onTap: _openSignToText,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreview() {
    if (_camera.isInitializing) {
      return Container(
        decoration: const BoxDecoration(gradient: AppColors.cardGradient),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_camera.isUnsupported || _camera.error != null) {
      return Container(
        decoration: const BoxDecoration(gradient: AppColors.cardGradient),
        padding: const EdgeInsets.all(16),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.videocam_off_rounded,
                  size: 40,
                  color: AppColors.secondaryAccent,
                ),
                const SizedBox(height: 12),
                Text(
                  'Camera unavailable',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Use Upload Image instead.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                GlPrimaryButton(
                  label: 'Upload Image',
                  icon: Icons.image_outlined,
                  onPressed: _openUpload,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!_camera.isInitialized || _camera.controller == null) {
      return Container(
        decoration: const BoxDecoration(gradient: AppColors.cardGradient),
        child: const Center(
          child: Text(
            'Initializing camera…',
            style: TextStyle(color: AppColors.secondaryText),
          ),
        ),
      );
    }

    return CameraPreview(_camera.controller!);
  }
}

class _OverlayIconButton extends StatelessWidget {
  const _OverlayIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.overlay,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: AppColors.mainText, size: 20),
        ),
      ),
    );
  }
}

class _SideControl extends StatelessWidget {
  const _SideControl({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardBackground.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Icon(icon, color: AppColors.mainText, size: 22),
        ),
      ),
    );
  }
}

class _DetectFab extends StatelessWidget {
  const _DetectFab({
    required this.active,
    required this.loading,
    required this.onPressed,
  });

  final bool active;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: loading ? null : onPressed,
        customBorder: const CircleBorder(),
        child: Ink(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.brandGradient,
            border: Border.all(
              color: AppColors.mainText.withValues(alpha: 0.25),
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryAccent.withValues(alpha: 0.45),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(
            active ? Icons.stop_rounded : Icons.play_arrow_rounded,
            color: AppColors.primaryBackground,
            size: 36,
          ),
        ),
      ),
    );
  }
}

class _HandGuidePainter extends CustomPainter {
  const _HandGuidePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.secondaryAccent.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.46),
      width: size.width * 0.64,
      height: size.height * 0.56,
    );

    const tick = 30.0;
    final corners = [
      (rect.topLeft, 1.0, 1.0),
      (rect.topRight, -1.0, 1.0),
      (rect.bottomLeft, 1.0, -1.0),
      (rect.bottomRight, -1.0, -1.0),
    ];
    for (final c in corners) {
      final o = c.$1;
      canvas.drawLine(o, Offset(o.dx + c.$2 * tick, o.dy), paint);
      canvas.drawLine(o, Offset(o.dx, o.dy + c.$3 * tick), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
