import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sightwalk/ml/money_classifier.dart';
import 'package:sightwalk/ml/object_detector.dart';

/// Builds a BGRA landscape frame where every pixel is black except the
/// top-left sensor pixel, which is pure red.
CameraImage _bgraFrame(int width, int height) {
  final bytes = Uint8List(width * height * 4);
  bytes[0] = 0; // B
  bytes[1] = 0; // G
  bytes[2] = 255; // R
  bytes[3] = 255; // A
  return CameraImage.fromPlatformInterface(
    CameraImageData(
      format: const CameraImageFormat(ImageFormatGroup.bgra8888, raw: 0),
      width: width,
      height: height,
      planes: [
        CameraImagePlane(
          bytes: bytes,
          bytesPerRow: width * 4,
          bytesPerPixel: 4,
        ),
      ],
    ),
  );
}

/// Builds a uniform-colour YUV420 frame (separate U and V planes).
CameraImage _yuvFrame(int width, int height, int y, int u, int v) {
  final cw = width ~/ 2, ch = height ~/ 2;
  return CameraImage.fromPlatformInterface(
    CameraImageData(
      format: const CameraImageFormat(ImageFormatGroup.yuv420, raw: 35),
      width: width,
      height: height,
      planes: [
        CameraImagePlane(
          bytes: Uint8List(width * height)..fillRange(0, width * height, y),
          bytesPerRow: width,
          bytesPerPixel: 1,
        ),
        CameraImagePlane(
          bytes: Uint8List(cw * ch)..fillRange(0, cw * ch, u),
          bytesPerRow: cw,
          bytesPerPixel: 1,
        ),
        CameraImagePlane(
          bytes: Uint8List(cw * ch)..fillRange(0, cw * ch, v),
          bytesPerRow: cw,
          bytesPerPixel: 1,
        ),
      ],
    ),
  );
}

List<int> _rgbAt(Uint8List buf, int x, int y) {
  final i = (y * 300 + x) * 3;
  return [buf[i], buf[i + 1], buf[i + 2]];
}

void main() {
  group('ObjectDetector.toRgbInput', () {
    test('rotates a landscape frame 90 degrees clockwise to portrait', () {
      final out = ObjectDetector.toRgbInput(_bgraFrame(600, 300), 90)!;
      expect(out.length, 300 * 300 * 3);
      // Sensor top-left ends up at the upright top-right.
      expect(_rgbAt(out, 299, 0), [255, 0, 0]);
      expect(_rgbAt(out, 0, 0), [0, 0, 0]);
    });

    test('leaves an already-portrait frame unrotated', () {
      final out = ObjectDetector.toRgbInput(_bgraFrame(300, 600), 90)!;
      expect(_rgbAt(out, 0, 0), [255, 0, 0]);
      expect(_rgbAt(out, 299, 0), [0, 0, 0]);
    });

    test('converts YUV420 to RGB', () {
      // Neutral chroma: grey stays grey.
      final grey = ObjectDetector.toRgbInput(
        _yuvFrame(640, 480, 128, 128, 128),
        90,
      )!;
      expect(_rgbAt(grey, 150, 150), [128, 128, 128]);

      // Pure red in BT.601 full range is roughly Y=76, U=85, V=255.
      final red = ObjectDetector.toRgbInput(
        _yuvFrame(640, 480, 76, 85, 255),
        90,
      )!;
      final px = _rgbAt(red, 150, 150);
      expect(px[0], greaterThan(240));
      expect(px[1], lessThan(15));
      expect(px[2], lessThan(15));
    });
  });

  test('MoneyClassifier.stripIndex drops the class index', () {
    expect(MoneyClassifier.stripIndex('2 10 ringgit'), '10 ringgit');
    expect(MoneyClassifier.stripIndex('5 5 sen'), '5 sen');
    expect(MoneyClassifier.stripIndex('ringgit'), 'ringgit');
  });
}
