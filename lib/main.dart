import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sightwalk/Screens/wrapper.dart';
import 'package:sightwalk/models/user.dart';
import 'package:provider/provider.dart';
import 'package:sightwalk/services/auth.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamProvider<TheUser?>.value(
      value: AuthService().user,
      initialData: null,
      child: const MaterialApp(
        home: Wrapper(), //tentukan dia login atau belum
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
// hebat awak ni
