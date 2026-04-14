import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_package_montessori2/src/flame/scene_factory.dart';
import 'package:flutter_package_montessori2/src/models/question.dart';
import 'package:flutter_package_montessori2/src/telemetry/telemetry_recorder.dart';

/// 문항 1개를 표시하는 Flame 게임 루트.
class MontessoriFlameGame extends FlameGame {
  MontessoriFlameGame({
    required this.question,
    required this.telemetry,
    this.onRequestSfx,
    this.onSceneCompleted,
  });

  final Question question;
  final TelemetryRecorder telemetry;
  final void Function(String sfxId)? onRequestSfx;
  final void Function()? onSceneCompleted;

  /// 마지막으로 씬을 붙인 캔버스 크기(리사이즈 시 재마운트해 `gameSize` 정합 유지).
  Vector2? _mountedCanvasSize;
  Component? _mountedScene;

  /// 기본 Flame 배경은 검정이라, 재시작 시 빈 캔버스가 잠깐 보이며 깜빡임처럼 느껴진다.
  @override
  Color backgroundColor() => const Color(0xFFFFFFFF);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // `super.onLoad()` 이후에도 prefix가 기본값으로 돌아갈 수 있어 다시 비운다.
    images.prefix = '';
    await _syncSceneToCanvas(size);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    unawaited(_syncSceneToCanvas(size));
  }

  Future<void> _syncSceneToCanvas(Vector2 canvasSize) async {
    if (canvasSize.x <= 0 || canvasSize.y <= 0) return;

    final sizeUnchanged = _mountedCanvasSize != null &&
        _mountedCanvasSize!.x == canvasSize.x &&
        _mountedCanvasSize!.y == canvasSize.y;

    // 이미 같은 크기로 씬이 붙어 있으면 재생성하지 않음.
    if (sizeUnchanged && _mountedScene != null && _mountedScene!.parent != null) {
      return;
    }

    // onLoad 직후 `await add(scene)` 도중에 onGameResize가 같은 크기로 오면
    // 기존 코드는 _mountedScene이 아직 null이라 여기까지 다시 들어와 씬이 이중 마운트됨.
    if (sizeUnchanged && _mountedScene != null && _mountedScene!.parent == null) {
      return;
    }

    _mountedScene?.removeFromParent();
    _mountedScene = null;
    _mountedCanvasSize = canvasSize.clone();

    final scene = SceneFactory.build(
      question: question,
      telemetry: telemetry,
      gameSize: Vector2(canvasSize.x, canvasSize.y),
      onRequestSfx: onRequestSfx,
      onSceneCompleted: onSceneCompleted,
    );
    // add 완료 전 onGameResize가 와도 위 분기로 중복 빌드를 막을 수 있도록 먼저 참조를 둔다.
    _mountedScene = scene;
    await add(scene);
  }
}
