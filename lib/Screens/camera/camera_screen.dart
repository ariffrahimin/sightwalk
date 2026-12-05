import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sightwalk/ml/object_detector.dart';
import 'package:sightwalk/services/tts.dart';

import 'components/bounding_box.dart';
import 'components/camera_structure.dart';

import 'dart:math' as math;

class LiveFeed extends StatefulWidget {
  final List<CameraDescription>? cameras;
  const LiveFeed(this.cameras, {super.key});
  @override
  State<LiveFeed> createState() => _LiveFeedState();
}

class _LiveFeedState extends State<LiveFeed> {
  ObjectDetector? _detector;
  List<Recognition> _recognitions = const [];
  int _imageHeight = 0;
  int _imageWidth = 0;

  /* 
  The set recognitions function assigns the values of recognitions, imageHeight and width to the variables defined here as callback
  */
  void setRecognitions(
    List<Recognition> recognitions,
    int imageHeight,
    int imageWidth,
  ) {
    setState(() {
      _recognitions = recognitions;
      _imageHeight = imageHeight;
      _imageWidth = imageWidth;
    });
  }

  @override
  void initState() {
    super.initState();
    // load tensorflow model and label from assets
    ObjectDetector.load().then((detector) {
      if (!mounted) {
        detector.close();
        return;
      }
      setState(() => _detector = detector);
      Tts.speak("slide to the right to navigate back home");
    });
  }

  @override
  void dispose() {
    _detector?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Size screen = MediaQuery.sizeOf(context);
    return GestureDetector(
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Real Time Object Detection',
            style: TextStyle(color: Colors.black),
          ),
          backgroundColor: Colors.amber[600],
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: _detector == null
            ? const Center(child: CircularProgressIndicator())
            : Stack(
                children: <Widget>[
                  CameraFeed(widget.cameras, _detector, setRecognitions),
                  BoundingBox(
                    _recognitions,
                    math.max(_imageHeight, _imageWidth),
                    math.min(_imageHeight, _imageWidth),
                    screen.height,
                    screen.width,
                  ),
                ],
              ),
      ),
      onHorizontalDragEnd: (details) {
        if ((details.primaryVelocity ?? 0) > 0) {
          Navigator.pop(context);
        }
      },
    );
  }
}
