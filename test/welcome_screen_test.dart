import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sightwalk/Screens/welcome/welcome_screen.dart';

void main() {
  testWidgets('Welcome screen shows register and login buttons', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));

    expect(find.text('REGISTER'), findsOneWidget);
    expect(find.text('LOGIN'), findsOneWidget);
  });
}
