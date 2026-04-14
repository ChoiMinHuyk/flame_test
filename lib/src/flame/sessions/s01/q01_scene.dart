import 'package:flame/components.dart';
import 'package:flutter_package_montessori2/src/flame/scenes_type/drag_drop_item_to_slots/item_to_slots_engine_scene.dart';
import 'package:flutter_package_montessori2/src/models/drag_drop_payload.dart';

/// 1차시 q01 전용 씬 엔트리.
///
/// 드래그 공통 엔진은 [ItemToSlotsEngineScene]를 사용하고,
/// 문항별 UI/배치 커스터마이징이 필요하면 이 클래스에서 확장한다.
class S01Q01Scene extends ItemToSlotsEngineScene {
  static const DragDropItemToSlotsPayload _payload = DragDropItemToSlotsPayload(
    logicalSize: DragDropLogicalSize(w: 900, h: 520),
    images: <String, String>{
      'bean': 'packages/flutter_package_montessori2/assets/images/s_01/image_01_bean.webp',
      'plate': 'packages/flutter_package_montessori2/assets/images/s_01/image_01_plate.webp',
    },
    snapCenterOffsetsLogical: <DragDropSnapOffset>[
      DragDropSnapOffset(dx: 0, dy: -66),
      DragDropSnapOffset(dx: -100, dy: -10),
      DragDropSnapOffset(dx: 100, dy: -10),
    ],
    slots: <DragDropSlot>[
      DragDropSlot(
        id: 'slot-plate',
        x: 50,
        y: 10,
        w: 800,
        h: 360,
        imageKey: 'plate',
        hitExtendTop: 180,
        hitCenterShiftDx: 20,
        snapCenterShiftDx: 40,
      ),
    ],
    pieces: <DragDropPiece>[
      DragDropPiece(
        id: 'piece-1',
        label: '콩1',
        x: 269,
        y: 400,
        w: 90,
        h: 90,
        targetSlotId: 'slot-plate',
        imageKey: 'bean',
      ),
      DragDropPiece(
        id: 'piece-2',
        label: '콩2',
        x: 405,
        y: 400,
        w: 90,
        h: 90,
        targetSlotId: 'slot-plate',
        imageKey: 'bean',
      ),
      DragDropPiece(
        id: 'piece-3',
        label: '콩3',
        x: 541,
        y: 400,
        w: 90,
        h: 90,
        targetSlotId: 'slot-plate',
        imageKey: 'bean',
      ),
    ],
  );

  S01Q01Scene({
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
    final slot = payload.slots.firstWhere((e) => e.id == 'slot-plate');
    await addSceneImageByKey(
      imageKey: slot.imageKey,
      imagePaths: payload.images,
      position: toWorld(slot.x, slot.y),
      size: Vector2(slot.w * scale, slot.h * scale),
      priority: -1,
    );
  }
}
