import 'package:flutter/widgets.dart';

class CGestureDetector extends StatefulWidget {
  final Function onTap;
  final GestureTapDownCallback? onTapDown;
  final GestureLongPressCallback? onLongPress;
  final Widget child;
  final int clickInterval;

  const CGestureDetector({super.key, required this.onTap, required this.child, this.onTapDown, this.onLongPress, this.clickInterval = 300});

  @override
  State<CGestureDetector> createState() => _CGestureDetectorState();
}

class _CGestureDetectorState extends State<CGestureDetector> {
  int lastClickTime = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        int currentClickTime = DateTime.now().millisecondsSinceEpoch;
        int elapsedTime = currentClickTime - lastClickTime;
        lastClickTime = currentClickTime;
        if (elapsedTime > widget.clickInterval) {
          widget.onTap();
        }
      },
      onTapDown: widget.onTapDown,
      onLongPress: widget.onLongPress,
      child: widget.child,
    );
  }
}