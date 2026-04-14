/// 씬 타입(문항 `sceneKind` 문자열과 매핑).
///
/// - [dragDropItemToSlots] → Flame: `lib/src/flame/scenes_type/drag_drop_item_to_slots/`
/// - [clickSelect] → Flame: `lib/src/flame/scenes_type/click_select/`
enum SceneKind {
  dragDropItemToSlots,
  clickSelect,
  unknown,
}

SceneKind sceneKindFromString(String raw) {
  switch (raw) {
    case 'dragDropItemToSlots':
      return SceneKind.dragDropItemToSlots;
    case 'clickSelect':
      return SceneKind.clickSelect;
    default:
      return SceneKind.unknown;
  }
}

String sceneKindToString(SceneKind kind) {
  switch (kind) {
    case SceneKind.dragDropItemToSlots:
      return 'dragDropItemToSlots';
    case SceneKind.clickSelect:
      return 'clickSelect';
    case SceneKind.unknown:
      return 'unknown';
  }
}
