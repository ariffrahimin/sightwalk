import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sightwalk/ml/money_classifier.dart';
import 'package:sightwalk/services/tts.dart';

class Cash extends StatefulWidget {
  const Cash({super.key});

  @override
  State<Cash> createState() => _CashState();
}

class _CashState extends State<Cash> {
  final ImagePicker _picker = ImagePicker();
  MoneyClassifier? _classifier;
  String? _result;
  File? _image;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    MoneyClassifier.load().then((classifier) {
      if (!mounted) {
        classifier.close();
        return;
      }
      setState(() {
        _classifier = classifier;
        _loading = false;
      });
      Tts.speak(
        "Slide to the left to take a picture, and slide to the right to navigate back home",
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    final result = _result;
    return GestureDetector(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Money Classifier'),
          backgroundColor: Colors.amberAccent,
        ),
        body: _loading
            ? Container(
                alignment: Alignment.center,
                child: const CircularProgressIndicator(),
              )
            : SizedBox(
                width: MediaQuery.sizeOf(context).width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    image == null
                        ? Container()
                        : Flexible(child: Image.file(image)),
                    const SizedBox(height: 20),
                    result != null
                        ? Text(
                            result,
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 20.0,
                              background: Paint()..color = Colors.white,
                            ),
                          )
                        : Container(),
                  ],
                ),
              ),
        floatingActionButton: FloatingActionButton(
          onPressed: pickImage,
          child: const Icon(Icons.image),
        ),
      ),
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity < 0) {
          pickImage();
        } else if (velocity > 0) {
          Navigator.pop(context);
        }
      },
    );
  }

  Future<void> pickImage() async {
    final classifier = _classifier;
    if (classifier == null || _loading) return;

    // A small image is plenty for a 224x224 model and keeps decoding fast.
    final picked = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 640,
      maxHeight: 640,
    );
    if (picked == null) {
      debugPrint("No image Selected");
      return;
    }
    setState(() {
      _image = File(picked.path);
      _loading = true;
    });

    await classifyImage(classifier, picked.path);
  }

  Future<void> classifyImage(MoneyClassifier classifier, String path) async {
    Classification? output;
    try {
      output = await classifier.classifyFile(path, threshold: 0.5);
    } catch (e) {
      debugPrint('Classification failed: $e');
    }
    if (!mounted) return;
    final text =
        output?.label ?? 'Could not identify the money, please try again';
    setState(() {
      _loading = false;
      _result = text;
    });
    Tts.speak(text);
  }

  @override
  void dispose() {
    _classifier?.close();
    super.dispose();
  }
}
