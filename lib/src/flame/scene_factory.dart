import 'package:flame/components.dart';
import 'package:flutter_package_montessori2/src/flame/scenes_type/drag_drop_item_to_slots/item_to_slots_dnd_scene.dart';
import 'package:flutter_package_montessori2/src/flame/scenes_type/unsupported/unsupported_scene.dart';
import 'package:flutter_package_montessori2/src/flame/scene_base.dart';
import 'package:flutter_package_montessori2/src/flame/sessions/s01/q01_scene.dart';
import 'package:flutter_package_montessori2/src/flame/sessions/s01/q02_scene.dart';
import 'package:flutter_package_montessori2/src/flame/sessions/s01/q05_scene.dart';
import 'package:flutter_package_montessori2/src/flame/sessions/s01/q06_scene.dart';
import 'package:flutter_package_montessori2/src/flame/sessions/s01/q03_scene.dart';
import 'package:flutter_package_montessori2/src/models/question.dart';
import 'package:flutter_package_montessori2/src/models/scene_kind.dart';
import 'package:flutter_package_montessori2/src/telemetry/telemetry_recorder.dart';

/// `Question` → 씬 인스턴스.
abstract final class SceneFactory {
  static SceneBase build({
    required Question question,
    required TelemetryRecorder telemetry,
    required Vector2 gameSize,
    void Function(String sfxId)? onRequestSfx,
    void Function()? onSceneCompleted,
  }) {
    switch (question.sceneKind) {
      case SceneKind.dragDropItemToSlots:
        switch (question.id) {
          case 'q1':
            return S01Q01Scene(
              question: question,
              telemetry: telemetry,
              gameSize: gameSize,
              onRequestSfx: onRequestSfx,
              onSceneCompleted: onSceneCompleted,
            );
          case 'q2':
            return S01Q02Scene(
              question: question,
              telemetry: telemetry,
              gameSize: gameSize,
              onRequestSfx: onRequestSfx,
              onSceneCompleted: onSceneCompleted,
            );
          case 'q5':
            return S01Q05Scene(
              question: question,
              telemetry: telemetry,
              gameSize: gameSize,
              onRequestSfx: onRequestSfx,
              onSceneCompleted: onSceneCompleted,
            );
          case 'q6':
            return S01Q06Scene(
              question: question,
              telemetry: telemetry,
              gameSize: gameSize,
              onRequestSfx: onRequestSfx,
              onSceneCompleted: onSceneCompleted,
            );
          default:
            return ItemToSlotsDnDScene(
              question: question,
              telemetry: telemetry,
              gameSize: gameSize,
              onRequestSfx: onRequestSfx,
              onSceneCompleted: onSceneCompleted,
            );
        }
      case SceneKind.clickSelect:
        switch (question.id) {
          case 'q3':
            return S01Q03Scene(
              question: question,
              telemetry: telemetry,
              gameSize: gameSize,
              onRequestSfx: onRequestSfx,
              onSceneCompleted: onSceneCompleted,
            );
          default:
            return UnsupportedScene(
              question: question,
              telemetry: telemetry,
              onRequestSfx: onRequestSfx,
              onSceneCompleted: onSceneCompleted,
            );
        }
      case SceneKind.unknown:
        return UnsupportedScene(
          question: question,
          telemetry: telemetry,
          onRequestSfx: onRequestSfx,
          onSceneCompleted: onSceneCompleted,
        );
    }
  }
}
