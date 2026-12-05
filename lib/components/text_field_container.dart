import 'package:material_ui/material_ui.dart';
import 'package:sightwalk/constants.dart';

class TextFieldContainer extends StatelessWidget {
  final Widget? child;
  const TextFieldContainer({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.sizeOf(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      width: size.width * 0.8,
      decoration: BoxDecoration(
        color: kPrimaryTextFieldColor,
        borderRadius: BorderRadius.circular(60),
      ),
      child: child,
    );
  }
}
