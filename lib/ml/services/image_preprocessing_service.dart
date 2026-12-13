import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;

import '../models/model_metadata.dart';

/// Converts camera frames and gallery images into tensors matching the
/// trained model's expected input format (size, channels, normalization).
///
/// For GestuLens MobileNetV2: 160×160 RGB float32 in **0–255**.
/// Do not apply x/127.5-1 here — that lives inside the TFLite model.
class ImagePreprocessingService {
  /// Decode image bytes (JPEG/PNG), bake EXIF orientation, produce model buffer.
  Float32List? preprocessBytes(Uint8List bytes, ModelMetadata metadata) {
    var decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    decoded = img.bakeOrientation(decoded);
    return _toTensor(decoded, metadata);
  }

  /// Convert a camera [CameraImage] (YUV420 / BGRA8888) to a tensor.
  Float32List? preprocessCameraImage(
    CameraImage cameraImage,
    ModelMetadata metadata, {
    int rotationDegrees = 0,
  }) {
    final rgb = _cameraImageToRgb(cameraImage);
    if (rgb == null) return null;

    img.Image oriented = rgb;
    if (rotationDegrees != 0) {
      oriented = img.copyRotate(rgb, angle: rotationDegrees);
    }
    return _toTensor(oriented, metadata);
  }

  Float32List _toTensor(img.Image source, ModelMetadata metadata) {
    final resized = img.copyResize(
      source,
      width: metadata.inputWidth,
      height: metadata.inputHeight,
      interpolation: img.Interpolation.linear,
    );

    final length =
        metadata.inputHeight * metadata.inputWidth * metadata.inputChannels;
    final buffer = Float32List(length);

    final useBgr = metadata.channelOrder.toUpperCase() == 'BGR';
    var i = 0;

    for (var y = 0; y < metadata.inputHeight; y++) {
      for (var x = 0; x < metadata.inputWidth; x++) {
        final pixel = resized.getPixel(x, y);
        final r = pixel.r.toDouble();
        final g = pixel.g.toDouble();
        final b = pixel.b.toDouble();

        final c0 = useBgr ? b : r;
        final c1 = g;
        final c2 = useBgr ? r : b;

        if (metadata.normalize) {
          buffer[i++] = (c0 - metadata.mean[0]) / metadata.std[0];
          buffer[i++] = (c1 - metadata.mean[1]) / metadata.std[1];
          buffer[i++] = (c2 - metadata.mean[2]) / metadata.std[2];
        } else {
          // Pass raw 0–255 floats; model applies x/127.5 - 1 internally.
          buffer[i++] = c0;
          buffer[i++] = c1;
          buffer[i++] = c2;
        }
      }
    }

    return buffer;
  }

  img.Image? _cameraImageToRgb(CameraImage cameraImage) {
    try {
      switch (cameraImage.format.group) {
        case ImageFormatGroup.yuv420:
          return _yuv420ToImage(cameraImage);
        case ImageFormatGroup.bgra8888:
          return _bgra8888ToImage(cameraImage);
        case ImageFormatGroup.nv21:
          return _nv21ToImage(cameraImage);
        default:
          return null;
      }
    } catch (_) {
      return null;
    }
  }

  img.Image _bgra8888ToImage(CameraImage cameraImage) {
    final plane = cameraImage.planes.first;
    return img.Image.fromBytes(
      width: cameraImage.width,
      height: cameraImage.height,
      bytes: plane.bytes.buffer,
      order: img.ChannelOrder.bgra,
      rowStride: plane.bytesPerRow,
    );
  }

  img.Image _yuv420ToImage(CameraImage cameraImage) {
    final width = cameraImage.width;
    final height = cameraImage.height;
    final yPlane = cameraImage.planes[0];
    final uPlane = cameraImage.planes[1];
    final vPlane = cameraImage.planes[2];

    final image = img.Image(width: width, height: height);

    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final yp = yPlane.bytes[y * yPlane.bytesPerRow + x];
        final uPixelStride = uPlane.bytesPerPixel ?? 1;
        final vPixelStride = vPlane.bytesPerPixel ?? 1;
        final uvIndex = (y ~/ 2) * uPlane.bytesPerRow + (x ~/ 2) * uPixelStride;
        final vvIndex = (y ~/ 2) * vPlane.bytesPerRow + (x ~/ 2) * vPixelStride;
        final up = uPlane.bytes[uvIndex];
        final vp = vPlane.bytes[vvIndex];

        final r = (yp + 1.370705 * (vp - 128)).round().clamp(0, 255);
        final g = (yp - 0.337633 * (up - 128) - 0.698001 * (vp - 128))
            .round()
            .clamp(0, 255);
        final b = (yp + 1.732446 * (up - 128)).round().clamp(0, 255);

        image.setPixelRgb(x, y, r, g, b);
      }
    }
    return image;
  }

  img.Image _nv21ToImage(CameraImage cameraImage) {
    final width = cameraImage.width;
    final height = cameraImage.height;
    final bytes = cameraImage.planes[0].bytes;
    final image = img.Image(width: width, height: height);

    final frameSize = width * height;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final yp = bytes[y * width + x] & 0xff;
        final uvIndex = frameSize + (y >> 1) * width + (x & ~1);
        final vp = bytes[uvIndex] & 0xff;
        final up = bytes[uvIndex + 1] & 0xff;

        final r = (yp + 1.370705 * (vp - 128)).round().clamp(0, 255);
        final g = (yp - 0.337633 * (up - 128) - 0.698001 * (vp - 128))
            .round()
            .clamp(0, 255);
        final b = (yp + 1.732446 * (up - 128)).round().clamp(0, 255);

        image.setPixelRgb(x, y, r, g, b);
      }
    }
    return image;
  }
}
