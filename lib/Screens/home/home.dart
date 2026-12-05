import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sightwalk/Screens/camera/camera_screen.dart';
import 'package:sightwalk/Screens/cashclassify/cash.dart';
import 'package:sightwalk/Screens/profile/profile.dart';
import 'package:sightwalk/components/button_3d.dart';
import 'package:sightwalk/services/tts.dart';
import 'package:simple_gesture_detector/simple_gesture_detector.dart';

//Voice guide for initialization -> User hear voice to guide towards the button.
//butang besar-besar

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<CameraDescription>? cameras;

  @override
  void initState() {
    super.initState();
    _setupCameras().then((_) {
      if (!mounted) return;
      setState(() {});
      Tts.speak(
        "Welcome to sightwalk, for instructions, please swipe to the right",
      );
    });
  }

  Future<void> _setupCameras() async {
    try {
      // initialize cameras.
      cameras = await availableCameras();
    } on CameraException catch (e) {
      debugPrint('Error ${e.code} \n Error Message: ${e.description}');
      // do something on error.
    }
  }

  void voiceObj() {
    debugPrint("Object Detection");
    Tts.speak("This button Lead to Object Detection Page, Hold to confirm");
  }

  void confirmObj() {
    debugPrint("Object Detection");
    Tts.speak("Navigating to Object Detection");
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return LiveFeed(cameras);
        },
      ),
    );
  }

  void intro() {
    debugPrint("Money classifier");
    Tts.speak(
      "There are two big buttons on the screen, at the top side, is the Realtime Object Detection Module, at the bottom side, is the money classification module. Tap once at the screen to identify the buttons",
    );
  }

  void voiceCash() {
    debugPrint("Money classifier");
    Tts.speak("This button Lead to Money classifier Page, Hold to confirm");
  }

  void confirmCash() {
    debugPrint("Money classifier");
    Tts.speak("Navigating to Money classifier");
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return const Cash();
        },
      ),
    );
  }

  Widget _bigButton({
    required String image,
    required String label,
    required VoidCallback onPressed,
    required VoidCallback onLongPress,
  }) {
    return SimpleGestureDetector(
      onLongPress: onLongPress,
      child: Button3D(
        backColor: Colors.amber.shade900,
        topColor: Colors.amber,
        borderRadius: BorderRadius.circular(30),
        height: 320,
        width: 350,
        onPressed: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Image.asset(image, height: 60.0, width: 60.0),
            Padding(
              padding: const EdgeInsets.only(left: 10.0),
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Scaffold(
        backgroundColor: Colors.amber[200],
        body: Container(
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/background.png'),
              alignment: Alignment.topCenter,
              fit: BoxFit.cover,
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _bigButton(
                  image: 'assets/images/eye2.png',
                  label: "Object Detection ",
                  onPressed: voiceObj,
                  onLongPress: confirmObj,
                ),
                const SizedBox(height: 12),
                _bigButton(
                  image: 'assets/images/money.png',
                  label: "Money Classifier  ",
                  onPressed: voiceCash,
                  onLongPress: confirmCash,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return const MyProfile();
                        },
                      ),
                    );
                  },
                  child: const Icon(Icons.person, size: 30),
                ),
              ],
            ),
          ),
        ),
      ),
      onHorizontalDragEnd: (details) {
        if ((details.primaryVelocity ?? 0) > 0) {
          intro();
        }
      },
    );
  }
}
