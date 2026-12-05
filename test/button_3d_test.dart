import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sightwalk/components/button_3d.dart';

void main() {
  testWidgets('Button3D calls onPressed when tapped', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: Button3D(
            onPressed: () => taps++,
            child: const Text('Press me'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Press me'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
}
