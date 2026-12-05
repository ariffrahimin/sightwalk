import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sightwalk/models/user.dart';
import 'package:sightwalk/Screens/authenticate/authenticate.dart';
import 'package:sightwalk/Screens/home/home.dart';

class Wrapper extends StatefulWidget {
  const Wrapper({super.key});

  @override
  State<Wrapper> createState() => _WrapperState();
}

class _WrapperState extends State<Wrapper> {
  @override
  Widget build(BuildContext context) {
    final user = Provider.of<TheUser?>(context);

    //return either home or auth widget
    if (user == null) {
      return const Authenticate();
    } else {
      return const Home();
    }
  }
}
