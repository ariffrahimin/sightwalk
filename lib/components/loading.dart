import 'package:material_ui/material_ui.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class Loading extends StatelessWidget {
  const Loading({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.amber,
      child: const Center(
        child: SpinKitPouringHourGlass(
          color: Colors.black,
          size: 100,
          duration: Duration(milliseconds: 1500),
        ),
      ),
    );
  }
}
