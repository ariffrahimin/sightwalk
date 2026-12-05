import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:camera/camera.dart';
import 'package:sightwalk/ml/object_detector.dart';

import 'dart:math' as math;

typedef Callback = void Function(List<Recognition> list, int h, int w);

class CameraFeed extends StatefulWidget {
  final List<CameraDescription>? cameras;
  final ObjectDetector? detector;
  final Callback setRecognitions;
  // The cameraFeed Class takes the cameras list, the loaded detector and the
  // setRecognitions function as argument
  const CameraFeed(
    this.cameras,
    this.detector,
    this.setRecognitions, {
    super.key,
  });

  @override
  State<CameraFeed> createState() => _CameraFeedState();
}

class _CameraFeedState extends State<CameraFeed> {
  CameraController? controller;
  bool isDetecting = false;

  @override
  void initState() {
    super.initState();
    final cameras = widget.cameras;
    if (cameras == null || cameras.isEmpty) {
      debugPrint('No Cameras Found.');
      return;
    }
    final camera = cameras[0];
    final c = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: defaultTargetPlatform == TargetPlatform.iOS
          ? ImageFormatGroup.bgra8888
          : ImageFormatGroup.yuv420,
    );
    controller = c;
    c
        .initialize()
        .then((_) {
          if (!mounted) {
            return;
          }
          setState(() {});

          c.startImageStream((CameraImage img) async {
            final detector = widget.detector;
            if (isDetecting || detector == null) return;
            isDetecting = true;
            try {
              final recognitions = await detector.detect(
                img,
                camera.sensorOrientation,
              );
              /*
          When setRecognitions is called here, the parameters are being passed on to the parent widget as callback. i.e. to the LiveFeed class
           */
              if (mounted) {
                widget.setRecognitions(recognitions, img.height, img.width);
              }
            } catch (e) {
              debugPrint('Detection failed: $e');
            } finally {
              isDetecting = false;
            }
          });
        })
        .catchError((Object e) {
          debugPrint('Camera error: $e');
        });
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    if (c == null || !c.value.isInitialized) {
      return Container();
    }

    var tmp = MediaQuery.sizeOf(context);
    var screenH = math.max(tmp.height, tmp.width);
    var screenW = math.min(tmp.height, tmp.width);
    tmp = c.value.previewSize!;
    var previewH = math.max(tmp.height, tmp.width);
    var previewW = math.min(tmp.height, tmp.width);
    var screenRatio = screenH / screenW;
    var previewRatio = previewH / previewW;

    return OverflowBox(
      maxHeight: screenRatio > previewRatio
          ? screenH
          : screenW / previewW * previewH,
      maxWidth: screenRatio > previewRatio
          ? screenH / previewH * previewW
          : screenW,
      child: CameraPreview(c),
    );
  }
}
