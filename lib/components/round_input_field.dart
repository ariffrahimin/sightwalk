import 'package:material_ui/material_ui.dart';
import 'package:sightwalk/components/text_field_container.dart';
import 'package:sightwalk/constants.dart';

class RoundInputField extends StatelessWidget {
  final String? hintText;
  final IconData? icon;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  const RoundInputField({
    super.key,
    this.validator,
    this.hintText,
    this.icon,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFieldContainer(
      child: TextFormField(
        validator: validator,
        onChanged: onChanged,
        decoration: InputDecoration(
          icon: Icon(icon, color: kPrimaryColor),
          hintText: hintText,
        ),
      ),
    );
  }
}
