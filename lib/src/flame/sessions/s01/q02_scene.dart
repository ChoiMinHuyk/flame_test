import 'package:flame/components.dart';
import 'package:flutter_package_montessori2/src/flame/scenes_type/drag_drop_item_to_slots/item_to_slots_engine_scene.dart';
import 'package:flutter_package_montessori2/src/models/drag_drop_payload.dart';

/// 1차시 q02 전용 씬 엔트리.
///
/// 드래그 공통 엔진은 [ItemToSlotsEngineScene]를 사용하고,
/// 문항별 UI/배치 커스터마이징이 필요하면 이 클래스에서 확장한다.
class S01Q02Scene extends ItemToSlotsEngineScene {
  static const DragDropItemToSlotsPayload _payload = DragDropItemToSlotsPayload(
    logicalSize: DragDropLogicalSize(w: 900, h: 520),
    images: <String, String>{
      'plate': 'packages/flutter_package_montessori2/assets/images/s_01/image_plate.webp',
      'bean': 'packages/flutter_package_montessori2/assets/images/s_01/image_02_bean.webp',
    },
    snapCenterOffsetsLogical: <DragDropSnapOffset>[
      DragDropSnapOffset(dx: -182, dy: 60),
      DragDropSnapOffset(dx: -120, dy: -60),
      DragDropSnapOffset(dx: 20, dy: 60),
      DragDropSnapOffset(dx: 80, dy: -60),
    ],
    slots: <DragDropSlot>[
      DragDropSlot(
        id: 'slot-plate',
        x: 50,
        y: 10,
        w: 800,
        h: 300,
        imageKey: 'plate',
        isDropTarget: true,
        hitExtendTop: 45,
        hitCenterShiftDx: 20,
        hitExtendBottom: -120,
        snapCenterShiftDx: 40,
      ),
    ],
    pieces: <DragDropPiece>[
      DragDropPiece(
        id: 'piece-1',
        label: '콩1',
        x: 201,
        y: 400,
        w: 80,
        h: 75,
        targetSlotId: 'slot-plate',
        imageKey: 'bean',
      ),
      DragDropPiece(
        id: 'piece-2',
        label: '콩2',
        x: 337,
        y: 400,
        w: 80,
        h: 75,
        targetSlotId: 'slot-plate',
        imageKey: 'bean',
      ),
      DragDropPiece(
        id: 'piece-3',
        label: '콩3',
        x: 473,
        y: 400,
        w: 80,
        h: 75,
        targetSlotId: 'slot-plate',
        imageKey: 'bean',
      ),
      DragDropPiece(
        id: 'piece-4',
        label: '콩4',
        x: 609,
        y: 400,
        w: 80,
        h: 75,
        targetSlotId: 'slot-plate',
        imageKey: 'bean',
      ),
    ],
  );

  S01Q02Scene({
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
