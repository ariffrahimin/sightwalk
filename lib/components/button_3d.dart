import 'package:material_ui/material_ui.dart';

/// A chunky "3D" push button: a coloured top face sitting on a darker base
/// that sinks when pressed.
///
/// Local replacement for `Button3D` from the discontinued `flutter_button`
/// package, which does not support Dart 3.
class Button3D extends StatefulWidget {
  const Button3D({
    super.key,
    required this.onPressed,
    required this.child,
    this.height = 60,
    this.width = 200,
    this.depth = 10,
    this.topColor = Colors.amber,
    this.backColor = const Color(0xFFFF6F00),
    this.borderRadius = const BorderRadius.all(Radius.circular(30)),
  });

  final VoidCallback? onPressed;
  final Widget child;
  final double height;
  final double width;
  final double depth;
  final Color topColor;
  final Color backColor;
  final BorderRadius borderRadius;

  @override
  State<Button3D> createState() => _Button3DState();
}

class _Button3DState extends State<Button3D> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final offset = _pressed ? widget.depth : 0.0;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onPressed,
        child: SizedBox(
          height: widget.height + widget.depth,
          width: widget.width,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: widget.height,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: widget.backColor,
                    borderRadius: widget.borderRadius,
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 60),
                left: 0,
                right: 0,
                top: offset,
                height: widget.height,
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: widget.topColor,
                    borderRadius: widget.borderRadius,
                  ),
                  child: widget.child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
