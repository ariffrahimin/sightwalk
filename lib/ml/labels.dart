import 'package:flutter/services.dart';

/// Loads a newline separated label file from the asset bundle.
Future<List<String>> loadLabels(String assetPath) async {
  final raw = await rootBundle.loadString(assetPath);
  return raw
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList(growable: false);
}
