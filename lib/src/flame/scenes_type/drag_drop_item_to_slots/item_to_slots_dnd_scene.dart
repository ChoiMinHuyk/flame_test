import 'package:flutter_package_montessori2/src/flame/scenes_type/drag_drop_item_to_slots/item_to_slots_engine_scene.dart';
import 'package:flutter_package_montessori2/src/models/drag_drop_payload.dart';

/// JSON payload 기반 기본 DnD 씬 어댑터.
class ItemToSlotsDnDScene extends ItemToSlotsEngineScene {
  ItemToSlotsDnDScene({
    required super.question,
    required super.telemetry,
    required super.gameSize,
    super.onRequestSfx,
    super.onSceneCompleted,
  });
  @override
  DragDropItemToSlotsPayload? get dragDropPayload => question.dragDropPayload;
}
