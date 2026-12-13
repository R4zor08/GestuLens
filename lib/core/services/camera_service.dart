import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import '../constants/platform_capabilities.dart';

/// Manages camera lifecycle, permissions, and image-stream subscription.
class CameraService extends ChangeNotifier {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  int _cameraIndex = 0;
  bool _isStreaming = false;
  bool _isInitializing = false;
  bool _unsupported = false;
  bool _torchOn = false;
  String? _error;
  DateTime? _lastFrameAt;

  CameraController? get controller => _controller;
  bool get isInitialized => _controller?.value.isInitialized ?? false;
  bool get isStreaming => _isStreaming;
  bool get isInitializing => _isInitializing;
  bool get isUnsupported => _unsupported;
  bool get isTorchOn => _torchOn;
  String? get error => _error;
  bool get hasMultipleCameras => _cameras.length > 1;
  CameraLensDirection? get lensDirection =>
      _controller?.description.lensDirection;

  Future<bool> requestPermission() async {
    try {
      final status = await Permission.camera.request();
      if (status.isGranted) return true;
      if (status.isPermanentlyDenied) {
        _error =
            'Camera permission permanently denied. Open settings to enable.';
      } else {
        _error = 'Camera permission is required for live detection.';
      }
      notifyListeners();
      return false;
    } on MissingPluginException {
      // Desktop hosts may not implement permission_handler camera APIs.
      return true;
    } catch (e) {
      debugPrint('Camera permission error: $e');
      return true;
    }
  }

  Future<void> initialize({
    CameraLensDirection preferred = CameraLensDirection.front,
  }) async {
    if (_isInitializing) return;
    _isInitializing = true;
    _error = null;
    _unsupported = false;
    notifyListeners();

    try {
      if (!PlatformCapabilities.isLiveCameraSupported) {
        _unsupported = true;
        _error = PlatformCapabilities.liveCameraUnsupportedMessage;
        return;
      }

      final granted = await requestPermission();
      if (!granted) return;

      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        _error = 'No cameras found on this device.';
        return;
      }

      _cameraIndex = _cameras.indexWhere((c) => c.lensDirection == preferred);
      if (_cameraIndex < 0) _cameraIndex = 0;

      await _createController(_cameras[_cameraIndex]);
    } on MissingPluginException {
      _unsupported = true;
      _error = PlatformCapabilities.liveCameraUnsupportedMessage;
      debugPrint(_error);
    } catch (e) {
      final message = e.toString();
      if (message.contains('MissingPluginException') ||
          message.contains('availableCameras')) {
        _unsupported = true;
        _error = PlatformCapabilities.liveCameraUnsupportedMessage;
      } else {
        _error = 'Failed to initialize camera: $e';
      }
      debugPrint(_error);
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> _createController(CameraDescription description) async {
    await stopImageStream();
    await _controller?.dispose();

    _controller = CameraController(
      description,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    await _controller!.initialize();
    notifyListeners();
  }

  Future<void> switchCamera() async {
    if (_cameras.length < 2 || _unsupported) return;
    _torchOn = false;
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    await _createController(_cameras[_cameraIndex]);
  }

  Future<void> toggleTorch() async {
    if (_controller == null || !isInitialized || _unsupported) return;
    try {
      final next = !_torchOn;
      await _controller!.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      _torchOn = next;
      notifyListeners();
    } catch (e) {
      debugPrint('Torch not available: $e');
    }
  }

  Future<void> startImageStream(
    void Function(CameraImage image) onFrame, {
    int throttleMs = 250,
  }) async {
    if (_controller == null || !isInitialized || _isStreaming || _unsupported) {
      return;
    }

    _isStreaming = true;
    notifyListeners();

    await _controller!.startImageStream((image) {
      final now = DateTime.now();
      if (_lastFrameAt != null &&
          now.difference(_lastFrameAt!).inMilliseconds < throttleMs) {
        return;
      }
      _lastFrameAt = now;
      onFrame(image);
    });
  }

  Future<void> stopImageStream() async {
    if (_controller == null || !_isStreaming) {
      _isStreaming = false;
      return;
    }
    try {
      if (_controller!.value.isStreamingImages) {
        await _controller!.stopImageStream();
      }
    } catch (e) {
      debugPrint('stopImageStream: $e');
    }
    _isStreaming = false;
    notifyListeners();
  }

  Future<void> disposeController() async {
    await stopImageStream();
    await _controller?.dispose();
    _controller = null;
  }

  @override
  void dispose() {
    disposeController();
    super.dispose();
  }
}
