import 'package:material_ui/material_ui.dart';

import 'text_field_container.dart';

import 'package:sightwalk/constants.dart';

class RoundPasswordField extends StatelessWidget {
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  const RoundPasswordField({super.key, this.onChanged, this.validator});

  @override
  Widget build(BuildContext context) {
    return TextFieldContainer(
      child: TextFormField(
        validator: validator,
        obscureText: true,
        onChanged: onChanged,
        decoration: const InputDecoration(
          hintText: "Password",
          icon: Icon(Icons.lock, color: kPrimaryColor),
          suffixIcon: Icon(Icons.visibility, color: kPrimaryColor),
        ),
      ),
    );
  }
}
