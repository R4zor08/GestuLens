library;

/// Platform-aware ASL inference entrypoint.
///
/// - Mobile / desktop: real TensorFlow Lite (`asl_inference_service_io.dart`)
/// - Web: stub without dart:ffi (`asl_inference_service_web.dart`)
export 'asl_inference_service_io.dart'
    if (dart.library.html) 'asl_inference_service_web.dart';
