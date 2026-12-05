import 'package:material_ui/material_ui.dart';

class ExistAccount extends StatelessWidget {
  final bool login;
  final VoidCallback? press;
  const ExistAccount({super.key, this.login = true, this.press});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          login ? "Don't have an Account ?" : "Already have an Account ? ",
          style: const TextStyle(color: Colors.blueGrey),
        ),
        GestureDetector(
          onTap: press,
          child: Text(
            login ? "Sign Up" : "Login",
            style: TextStyle(
              color: Colors.blueGrey[700],
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
