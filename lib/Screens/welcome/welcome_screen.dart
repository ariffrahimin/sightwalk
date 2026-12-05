import 'package:material_ui/material_ui.dart';

import 'components/body.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: const Body());
  }
}
