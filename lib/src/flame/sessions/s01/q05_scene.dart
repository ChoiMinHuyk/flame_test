import 'package:flame/components.dart';
import 'package:flutter_package_montessori2/src/flame/scenes_type/drag_drop_item_to_slots/item_to_slots_engine_scene.dart';
import 'package:flutter_package_montessori2/src/models/drag_drop_payload.dart';

/// 1차시 q05 전용 씬 엔트리.
///
/// 드래그 공통 엔진은 [ItemToSlotsEngineScene]를 사용하고,
/// 문항별 UI/배치 커스터마이징이 필요하면 이 클래스에서 확장한다.
class S01Q05Scene extends ItemToSlotsEngineScene {
  static const DragDropItemToSlotsPayload _payload = DragDropItemToSlotsPayload(
    logicalSize: DragDropLogicalSize(w: 900, h: 520),
    images: <String, String>{
      'q1': 'packages/flutter_package_montessori2/assets/images/s_01/image_05_q1.webp',
      'q2': 'packages/flutter_package_montessori2/assets/images/s_01/image_05_q2.webp',
      'star': 'packages/flutter_package_montessori2/assets/images/s_01/image_05_starfish.webp',
      'turtle': 'packages/flutter_package_montessori2/assets/images/s_01/image_05_turtle.webp',
      'crab': 'packages/flutter_package_montessori2/assets/images/s_01/image_05_crab.webp',
    },
    snapCenterOffsetsLogical: <DragDropSnapOffset>[DragDropSnapOffset(dx: 0, dy: 0)],
    answerRule: DragDropAnswerRule(acceptedPieceIds: <String>['piece-crab'], requiredCorrectCount: 1),
    slots: <DragDropSlot>[
      DragDropSlot(
        id: 'slot-q1',
        x: 200,
        y: 28,
        w: 210,
        h: 210,
        imageKey: 'q1',
        isDropTarget: true,
        hitHorizontalInset: 0,
        hitExtendTop: 0,
        hitExtendBottom: 0,
        hitLogicalTopMin: 0,
      ),
      DragDropSlot(id: 'slot-q2', x: 410, y: 28, w: 210, h: 210, imageKey: 'q2', isDropTarget: false),
    ],
    pieces: <DragDropPiece>[
      DragDropPiece(
        id: 'piece-star',
        label: '불가사리',
        x: 102,
        y: 330,
        w: 140,
        h: 140,
        targetSlotId: 'slot-q1',
        imageKey: 'star',
      ),
      DragDropPiece(
        id: 'piece-turtle',
        label: '거북이',
        x: 350,
        y: 330,
        w: 140,
        h: 140,
        targetSlotId: 'slot-q1',
        imageKey: 'turtle',
      ),
      DragDropPiece(
        id: 'piece-crab',
        label: '게',
        x: 598,
        y: 330,
        w: 140,
        h: 140,
        targetSlotId: 'slot-q1',
        imageKey: 'crab',
      ),
    ],
  );

  S01Q05Scene({
    required super.question,
    required super.telemetry,
    required super.gameSize,
    super.onRequestSfx,
    super.onSceneCompleted,
  });

  @override
  DragDropItemToSlotsPayload? get dragDropPayload => _payload;

  @override
  bool get renderSlotImagesFromPayload => false;

  @override
  Future<void> onBuildQuestionUi({
    required DragDropItemToSlotsPayload payload,
    required double scale,
    required Vector2 worldOffset,
    required Vector2 Function(double x, double y) toWorld,
  }) async {
    for (final slot in payload.slots) {
      await addSceneImageByKey(
        imageKey: slot.imageKey,
        imagePaths: payload.images,
        position: toWorld(slot.x, slot.y),
        size: Vector2(slot.w * scale, slot.h * scale),
        priority: -1,
      );
    }
  }
}
