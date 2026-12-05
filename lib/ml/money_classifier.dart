import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import 'labels.dart';

class Classification {
  const Classification(this.label, this.confidence);

  /// Human readable label, e.g. "10 ringgit".
  final String label;
  final double confidence;
}

/// Classifies Malaysian ringgit notes and coins with the bundled
/// Teachable Machine model (`assets/modelv1.tflite`).
///
/// Input: 1x224x224x3 float32 normalised to [-1, 1]. Output: 1xN scores.
class MoneyClassifier {
  MoneyClassifier._(this._interpreter, this._labels);

  static const _modelAsset = 'assets/modelv1.tflite';
  static const _labelsAsset = 'assets/labelsv1.txt';
  static const _inputSize = 224;

  final Interpreter _interpreter;
  final List<String> _labels;

  static Future<MoneyClassifier> load() async {
    final interpreter = await Interpreter.fromAsset(_modelAsset);
    final labels = await loadLabels(_labelsAsset);
    return MoneyClassifier._(interpreter, labels);
  }

  /// Returns the best match above [threshold], or null if nothing is
  /// confident enough.
  Future<Classification?> classifyFile(
    String path, {
    double threshold = 0.5,
  }) async {
    final input = await Isolate.run(() => _preprocess(path));
    if (input == null) return null;

    final output = Float32List(_labels.length);
    _interpreter.run(input.buffer.asUint8List(), output.buffer);

    var best = 0;
    for (var i = 1; i < output.length; i++) {
      if (output[i] > output[best]) best = i;
    }
    if (output[best] < threshold) return null;
    return Classification(stripIndex(_labels[best]), output[best]);
  }

  void close() => _interpreter.close();

  /// Labels look like "2 10 ringgit"; drop the leading class index.
  @visibleForTesting
  static String stripIndex(String label) {
    final space = label.indexOf(' ');
    return space == -1 ? label : label.substring(space + 1);
  }

  static Future<Float32List?> _preprocess(String path) async {
    final decoded = await img.decodeImageFile(path);
    if (decoded == null) return null;
    final upright = img.bakeOrientation(decoded);
    final resized = img.copyResize(
      upright,
      width: _inputSize,
      height: _inputSize,
      interpolation: img.Interpolation.linear,
    );

    final input = Float32List(_inputSize * _inputSize * 3);
    var i = 0;
    for (final pixel in resized) {
      input[i++] = (pixel.r - 127.5) / 127.5;
      input[i++] = (pixel.g - 127.5) / 127.5;
      input[i++] = (pixel.b - 127.5) / 127.5;
    }
    return input;
  }
}
