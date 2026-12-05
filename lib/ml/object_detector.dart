import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:tflite_flutter/tflite_flutter.dart';

import 'labels.dart';

class Recognition {
  const Recognition({
    required this.label,
    required this.confidence,
    required this.rect,
  });

  final String label;
  final double confidence;

  /// Bounding box in normalised (0..1) coordinates of the upright frame.
  final Rect rect;
}

/// Real-time object detection with the bundled COCO SSD MobileNet model
/// (`assets/ssd_mobilenet.tflite`).
///
/// Input: 1x300x300x3 uint8 RGB. Outputs: boxes [1,10,4] (ymin, xmin, ymax,
/// xmax), classes [1,10], scores [1,10], count [1].
class ObjectDetector {
  ObjectDetector._(this._interpreter, this._isolate, this._labels);

  static const _modelAsset = 'assets/ssd_mobilenet.tflite';
  static const _labelsAsset = 'assets/ssd_mobilenet.txt';
  static const _inputSize = 300;
  static const _maxResults = 10;

  final Interpreter _interpreter;
  final IsolateInterpreter _isolate;
  final List<String> _labels;

  static Future<ObjectDetector> load() async {
    final interpreter = await Interpreter.fromAsset(_modelAsset);
    interpreter.allocateTensors();
    final isolate = await IsolateInterpreter.create(
      address: interpreter.address,
    );
    final labels = await loadLabels(_labelsAsset);
    return ObjectDetector._(interpreter, isolate, labels);
  }

  /// Runs detection on a camera frame. [sensorOrientation] is the camera's
  /// clockwise rotation (degrees) needed to make the frame upright.
  ///
  /// Keeps only the best box per class, like the old `tflite` plugin did
  /// with `numResultsPerClass: 1`.
  Future<List<Recognition>> detect(
    CameraImage image,
    int sensorOrientation, {
    double threshold = 0.7,
  }) async {
    final input = toRgbInput(image, sensorOrientation);
    if (input == null) return const [];

    final boxes = Float32List(_maxResults * 4);
    final classes = Float32List(_maxResults);
    final scores = Float32List(_maxResults);
    final count = Float32List(1);
    await _isolate.runForMultipleInputs(
      [input],
      {0: boxes.buffer, 1: classes.buffer, 2: scores.buffer, 3: count.buffer},
    );

    final best = <String, Recognition>{};
    final n = count[0].toInt().clamp(0, _maxResults);
    for (var i = 0; i < n; i++) {
      final score = scores[i];
      if (score < threshold) continue;
      // Label file starts with a "???" background entry.
      final labelIndex = classes[i].toInt() + 1;
      if (labelIndex < 0 || labelIndex >= _labels.length) continue;
      final label = _labels[labelIndex];
      if (best.containsKey(label) && best[label]!.confidence >= score) {
        continue;
      }
      final top = boxes[i * 4].clamp(0.0, 1.0);
      final left = boxes[i * 4 + 1].clamp(0.0, 1.0);
      final bottom = boxes[i * 4 + 2].clamp(0.0, 1.0);
      final right = boxes[i * 4 + 3].clamp(0.0, 1.0);
      best[label] = Recognition(
        label: label,
        confidence: score,
        rect: Rect.fromLTRB(left, top, right, bottom),
      );
    }
    return best.values.toList(growable: false);
  }

  Future<void> close() async {
    await _isolate.close();
    _interpreter.close();
  }

  /// Converts a YUV420 (Android) or BGRA8888 (iOS) frame into a 300x300 RGB
  /// buffer, rotating it upright and resizing with nearest-neighbour
  /// sampling in a single pass.
  @visibleForTesting
  static Uint8List? toRgbInput(CameraImage image, int sensorOrientation) {
    final w = image.width;
    final h = image.height;
    // The app is locked to portrait, so a landscape frame needs rotating.
    final rotation = w > h
        ? (sensorOrientation == 0 ? 90 : sensorOrientation)
        : 0;
    final uprightW = (rotation == 90 || rotation == 270) ? h : w;
    final uprightH = (rotation == 90 || rotation == 270) ? w : h;

    final out = Uint8List(_inputSize * _inputSize * 3);
    final format = image.format.group;
    final isYuv = format == ImageFormatGroup.yuv420 && image.planes.length >= 3;
    final isBgra = format == ImageFormatGroup.bgra8888;
    if (!isYuv && !isBgra) return null;

    final p0 = image.planes[0];
    var o = 0;
    for (var ty = 0; ty < _inputSize; ty++) {
      final uy = ty * uprightH ~/ _inputSize;
      for (var tx = 0; tx < _inputSize; tx++) {
        final ux = tx * uprightW ~/ _inputSize;
        int sx, sy;
        switch (rotation) {
          case 90:
            sx = uy;
            sy = h - 1 - ux;
          case 180:
            sx = w - 1 - ux;
            sy = h - 1 - uy;
          case 270:
            sx = w - 1 - uy;
            sy = ux;
          default:
            sx = ux;
            sy = uy;
        }

        if (isBgra) {
          final idx = sy * p0.bytesPerRow + sx * 4;
          out[o++] = p0.bytes[idx + 2];
          out[o++] = p0.bytes[idx + 1];
          out[o++] = p0.bytes[idx];
        } else {
          final pu = image.planes[1];
          final pv = image.planes[2];
          final yv = p0.bytes[sy * p0.bytesPerRow + sx];
          final cx = sx >> 1, cy = sy >> 1;
          final u =
              pu.bytes[cy * pu.bytesPerRow + cx * (pu.bytesPerPixel ?? 1)] -
              128;
          final v =
              pv.bytes[cy * pv.bytesPerRow + cx * (pv.bytesPerPixel ?? 1)] -
              128;
          out[o++] = (yv + 1.402 * v).round().clamp(0, 255);
          out[o++] = (yv - 0.344136 * u - 0.714136 * v).round().clamp(0, 255);
          out[o++] = (yv + 1.772 * u).round().clamp(0, 255);
        }
      }
    }
    return out;
  }
}
