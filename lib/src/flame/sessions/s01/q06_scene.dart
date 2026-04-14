import 'package:flame/components.dart';
import 'package:flutter_package_montessori2/src/flame/scenes_type/drag_drop_item_to_slots/item_to_slots_engine_scene.dart';
import 'package:flutter_package_montessori2/src/models/drag_drop_payload.dart';

/// 1차시 q06 전용 씬.
///
/// 3개의 1x2 박스를 배치하고, 각 박스 좌측에는 고정 이미지를,
/// 우측에는 매칭 드롭 히트박스를 둔다.
class S01Q06Scene extends ItemToSlotsEngineScene {
  // image_box.webp 원본 비율을 유지한 채 medium_large로 확대.
  static const double _kBoxWidth = 286;
  static const double _kBoxHeight = 154;
  // 박스 내부 실제 칸 영역(테두리/중앙선 여백 제외) 보정값.
  static const double _kCellSize = 124;
  static const double _kCellOffsetY = 15;
  static const double _kLeftCellOffsetX = 11;
  static const double _kRightCellOffsetX = 151;
  static const double _kFixedIconSize = 98;
  static const double _kPieceSize = 130;
  static const double _kPlacedSnapScale = _kFixedIconSize / _kPieceSize;
  static const double _kTopBoxX = 307;
  static const double _kTopBoxY = 24;
  static const double _kBottomLeftBoxX = 140;
  static const double _kBottomRightBoxX = 474;
  static const double _kBottomBoxesY = 196;

  static const DragDropItemToSlotsPayload _payload = DragDropItemToSlotsPayload(
    logicalSize: DragDropLogicalSize(w: 900, h: 520),
    images: <String, String>{
      'box': 'packages/flutter_package_montessori2/assets/images/s_01/image_box.webp',
      'star': 'packages/flutter_package_montessori2/assets/images/s_01/image_05_starfish.webp',
      'turtle': 'packages/flutter_package_montessori2/assets/images/s_01/image_05_turtle.webp',
      'crab': 'packages/flutter_package_montessori2/assets/images/s_01/image_05_crab.webp',
    },
    snapCenterOffsetsLogical: <DragDropSnapOffset>[DragDropSnapOffset(dx: 0, dy: 0)],
    answerRule: DragDropAnswerRule(
      acceptedPieceIds: <String>['piece-crab', 'piece-star', 'piece-turtle'],
      requiredCorrectCount: 3,
    ),
    slots: <DragDropSlot>[
      DragDropSlot(
        id: 'box-top',
        x: _kTopBoxX,
        y: _kTopBoxY,
        w: _kBoxWidth,
        h: _kBoxHeight,
        imageKey: 'box',
        isDropTarget: false,
      ),
      DragDropSlot(
        id: 'target-top-right',
        x: _kTopBoxX + _kRightCellOffsetX,
        y: _kTopBoxY + _kCellOffsetY,
        w: _kCellSize,
        h: _kCellSize,
        isDropTarget: true,
        hitHorizontalInset: 8,
        hitExtendTop: 0,
        hitExtendBottom: 0,
        hitLogicalTopMin: 0,
        hitboxColorValue: 0xFFE53935,
      ),
      DragDropSlot(
        id: 'box-bottom-left',
        x: _kBottomLeftBoxX,
        y: _kBottomBoxesY,
        w: _kBoxWidth,
        h: _kBoxHeight,
        imageKey: 'box',
        isDropTarget: false,
      ),
      DragDropSlot(
        id: 'target-bottom-left-right',
        x: _kBottomLeftBoxX + _kRightCellOffsetX,
        y: _kBottomBoxesY + _kCellOffsetY,
        w: _kCellSize,
        h: _kCellSize,
        isDropTarget: true,
        hitHorizontalInset: 8,
        hitExtendTop: 0,
        hitExtendBottom: 0,
        hitLogicalTopMin: 0,
        hitboxColorValue: 0xFF1E88E5,
      ),
      DragDropSlot(
        id: 'box-bottom-right',
        x: _kBottomRightBoxX,
        y: _kBottomBoxesY,
        w: _kBoxWidth,
        h: _kBoxHeight,
        imageKey: 'box',
        isDropTarget: false,
      ),
      DragDropSlot(
        id: 'target-bottom-right-right',
        x: _kBottomRightBoxX + _kRightCellOffsetX,
        y: _kBottomBoxesY + _kCellOffsetY,
        w: _kCellSize,
        h: _kCellSize,
        isDropTarget: true,
        hitHorizontalInset: 8,
        hitExtendTop: 0,
        hitExtendBottom: 0,
        hitLogicalTopMin: 0,
        hitboxColorValue: 0xFF43A047,
      ),
    ],
    pieces: <DragDropPiece>[
      DragDropPiece(
        id: 'piece-star',
        label: '불가사리',
        x: 102,
        y: 378,
        w: _kPieceSize,
        h: _kPieceSize,
        targetSlotId: 'target-bottom-left-right',
        imageKey: 'star',
        snapScale: _kPlacedSnapScale,
      ),
      DragDropPiece(
        id: 'piece-turtle',
        label: '거북이',
        x: 350,
        y: 378,
        w: _kPieceSize,
        h: _kPieceSize,
        targetSlotId: 'target-bottom-right-right',
        imageKey: 'turtle',
        snapScale: _kPlacedSnapScale,
      ),
      DragDropPiece(
        id: 'piece-crab',
        label: '게',
        x: 598,
        y: 378,
        w: _kPieceSize,
        h: _kPieceSize,
        targetSlotId: 'target-top-right',
        imageKey: 'crab',
        snapScale: _kPlacedSnapScale,
      ),
    ],
  );

  S01Q06Scene({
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
    // 1) 1x2 박스 배경
    for (final id in <String>['box-top', 'box-bottom-left', 'box-bottom-right']) {
      final slot = payload.slots.firstWhere((e) => e.id == id);
      await addSceneImageByKey(
        imageKey: slot.imageKey,
        imagePaths: payload.images,
        position: toWorld(slot.x, slot.y),
        size: Vector2(slot.w * scale, slot.h * scale),
        priority: -2,
      );
    }

    // 2) 좌측 고정 객체(상단: 게, 하단 좌: 불가사리, 하단 우: 거북이)
    await addSceneImageByKey(
      imageKey: 'crab',
      imagePaths: payload.images,
      position: toWorld(
        _kTopBoxX + _kLeftCellOffsetX + (_kCellSize - _kFixedIconSize) / 2,
        _kTopBoxY + _kCellOffsetY + (_kCellSize - _kFixedIconSize) / 2,
      ),
      size: Vector2(_kFixedIconSize * scale, _kFixedIconSize * scale),
      priority: -1,
    );
    await addSceneImageByKey(
      imageKey: 'star',
      imagePaths: payload.images,
      position: toWorld(
        _kBottomLeftBoxX + _kLeftCellOffsetX + (_kCellSize - _kFixedIconSize) / 2,
        _kBottomBoxesY + _kCellOffsetY + (_kCellSize - _kFixedIconSize) / 2,
      ),
      size: Vector2(_kFixedIconSize * scale, _kFixedIconSize * scale),
      priority: -1,
    );
    await addSceneImageByKey(
      imageKey: 'turtle',
      imagePaths: payload.images,
      position: toWorld(
        _kBottomRightBoxX + _kLeftCellOffsetX + (_kCellSize - _kFixedIconSize) / 2,
        _kBottomBoxesY + _kCellOffsetY + (_kCellSize - _kFixedIconSize) / 2,
      ),
      size: Vector2(_kFixedIconSize * scale, _kFixedIconSize * scale),
      priority: -1,
    );
  }
}
