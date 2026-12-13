import 'package:flutter/foundation.dart';

/// Runtime feature support for GestuLens platforms.
abstract final class PlatformCapabilities {
  /// Official `camera` plugin targets Android, iOS, and web (`camera_web`).
  /// Windows / Linux / macOS desktop do not provide `availableCameras`.
  static bool get isLiveCameraSupported {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  static String get liveCameraUnsupportedMessage {
    final platform = switch (defaultTargetPlatform) {
      TargetPlatform.windows => 'Windows desktop',
      TargetPlatform.linux => 'Linux desktop',
      TargetPlatform.macOS => 'macOS desktop',
      _ => 'this platform',
    };
    return 'Live camera preview is not available on $platform. '
        'Use Upload Image for recognition, or run GestuLens on an Android device.';
  }
}
