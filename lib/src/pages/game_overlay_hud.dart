import 'package:flutter/material.dart';

/// (선택) 게임 위 오버레이 HUD 자리.
class GameOverlayHud extends StatelessWidget {
  const GameOverlayHud({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return child ?? const SizedBox.shrink();
  }
}
