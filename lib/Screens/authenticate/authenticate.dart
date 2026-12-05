import 'package:material_ui/material_ui.dart';
import 'package:sightwalk/Screens/welcome/welcome_screen.dart';

class Authenticate extends StatefulWidget {
  const Authenticate({super.key});

  @override
  State<Authenticate> createState() => _AuthenticateState();
}

class _AuthenticateState extends State<Authenticate> {
  @override
  Widget build(BuildContext context) {
    return const WelcomeScreen();
  }
}
