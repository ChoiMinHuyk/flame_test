import 'package:flame/components.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_package_montessori2/src/flame/scene_base.dart';
import 'package:flutter_package_montessori2/src/models/scene_kind.dart';

/// 알 수 없는 `sceneKind`일 때 표시.
class UnsupportedScene extends SceneBase {
  UnsupportedScene({
    required super.question,
    required super.telemetry,
    super.onRequestSfx,
    super.onSceneCompleted,
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    telemetry.beginScene(
      questionId: question.id,
      sceneKind: sceneKindToString(question.sceneKind),
    );
    await add(
      RectangleComponent(
        size: findGame()!.size,
        paint: Paint()..color = Colors.white,
        priority: -2000,
      ),
    );
    await add(
      TextComponent(
        text: '지원하지 않는 문항입니다: ${question.id}',
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 18,
          ),
        ),
        position: Vector2(24, 24),
      ),
    );
  }
}
