import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_package_montessori2/src/flame/scene_base.dart';
import 'package:flutter_package_montessori2/src/models/drag_drop_payload.dart';
import 'package:flutter_package_montessori2/src/models/scene_kind.dart';
import 'package:flutter_package_montessori2/src/telemetry/telemetry_recorder.dart';

const List<DragDropSnapOffset> _kDefaultSnapCenterOffsetsLogical = <DragDropSnapOffset>[
  DragDropSnapOffset(dx: -220, dy: -6),
  DragDropSnapOffset(dx: -72, dy: 4),
  DragDropSnapOffset(dx: 72, dy: -2),
  DragDropSnapOffset(dx: 200, dy: 6),
];

const double _kIdleHintPauseSeconds = 5.0;
const double _kIdleHintDurationSeconds = 1.0;
const double _kIdleHintMaxTurnRadians = math.pi / 10;

double _easeInOutSmooth(double t) => t * t * (3.0 - 2.0 * t);

Future<dynamic> _loadPayloadImage(FlameGame game, String path) async {
  game.images.prefix = '';
  return game.images.load(path);
}

Rect _dropHitRectWorld(
  DragDropSlot s,
  Vector2 worldOffset,
  double layoutScale, {
  double? horizontalInsetLogical,
  double? extendBottomLogical,
  double? logicalTopMin,
}) {
  final inset = horizontalInsetLogical ?? s.hitHorizontalInset;
  final bottomExtend = extendBottomLogical ?? s.hitExtendBottom;
  final topMin = logicalTopMin ?? s.hitLogicalTopMin;
  // 히트박스 중심 보정은 스냅 보정과 분리한다(과보정 방지).
  final centerShiftDx = s.hitCenterShiftDx;
  final left = s.x + inset + centerShiftDx;
  final right = s.x + s.w - inset + centerShiftDx;
  final safeLeft = math.min(left, right - 48);
  final safeRight = math.max(right, safeLeft + 48);
  final topLogical = math.max(topMin, s.y - s.hitExtendTop);
  final bottomLogical = s.y + s.h + bottomExtend;
  return Rect.fromLTRB(
    worldOffset.x + safeLeft * layoutScale,
    worldOffset.y + topLogical * layoutScale,
    worldOffset.x + safeRight * layoutScale,
    worldOffset.y + bottomLogical * layoutScale,
  );
}

Color _resolveSlotHitboxFillColor(DragDropSlot slot) {
  final raw = slot.hitboxColorValue;
  if (raw == null) return const Color(0x33FF0000);
  final rgb = raw & 0x00FFFFFF;
  return Color(0x33000000 | rgb);
}

Color _resolveSlotHitboxStrokeColor(DragDropSlot slot) {
  final raw = slot.hitboxColorValue;
  if (raw == null) return const Color(0xFFE53935);
  final rgb = raw & 0x00FFFFFF;
  return Color(0xFF000000 | rgb);
}

/// 공통 DnD 엔진 씬. payload 공급 방식만 각 문항 씬에서 결정한다.
abstract class ItemToSlotsEngineScene extends SceneBase {
  ItemToSlotsEngineScene({
    required super.question,
    required super.telemetry,
    required this.gameSize,
    super.onRequestSfx,
    super.onSceneCompleted,
  });

  final Vector2 gameSize;

  /// 문항별 레이아웃/정답 규칙 payload.
  DragDropItemToSlotsPayload? get dragDropPayload;

  /// true면 payload의 slot 이미지를 기본 렌더러로 그린다.
  @protected
  bool get renderSlotImagesFromPayload => true;

  /// 문항별 커스텀 UI(상단 박스/배경 등) 훅.
  @protected
  Future<void> onBuildQuestionUi({
    required DragDropItemToSlotsPayload payload,
    required double scale,
    required Vector2 worldOffset,
    required Vector2 Function(double x, double y) toWorld,
  }) async {}

  final Set<String> _placed = <String>{};
  Set<String>? _acceptedPieceIds;
  int _requiredCorrectCount = 0;
  final Map<String, int> _snapOrderBySlot = <String, int>{};
  final List<_PieceView> _pieceViews = <_PieceView>[];
  double _globalIdleSeconds = 0;

  void _resetIdleAfterHint() {
    _globalIdleSeconds = 0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_pieceViews.isEmpty) return;

    final anyDrag = _pieceViews.any((p) => p.isDragging);
    final anyHint = _pieceViews.any((p) => p.inIdleHint);
    if (anyDrag || anyHint) {
      _globalIdleSeconds = 0;
      return;
    }
    if (_pieceViews.every((p) => p.isLocked)) return;

    _globalIdleSeconds += dt;
    if (_globalIdleSeconds >= _kIdleHintPauseSeconds) {
      _globalIdleSeconds = 0;
      for (final p in _pieceViews) {
        if (!p.isLocked) {
          p.startIdleHint();
        }
      }
    }
  }

  int _consumeSnapOrder(String slotId) {
    final i = _snapOrderBySlot[slotId] ?? 0;
    _snapOrderBySlot[slotId] = i + 1;
    return i;
  }

  void _onPieceDragBegan(_PieceView active) {
    _globalIdleSeconds = 0;
    for (final p in _pieceViews) {
      p.cancelIdleHint();
    }
    for (final p in _pieceViews) {
      if (!identical(p, active)) {
        p.onPeerDragStarted();
      }
    }
  }

  void _onAnyPieceDragEnded() {
    for (final p in _pieceViews) {
      p.tryResumeIdleShake();
    }
  }

  @override
  Future<void> onLoad() async {
    final payload = dragDropPayload;
    if (payload == null) {
      await add(
        TextComponent(
          text: 'DnD payload가 없습니다.',
          textRenderer: TextPaint(style: const TextStyle(color: Colors.white, fontSize: 18)),
          position: Vector2(16, 16),
        ),
      );
      return;
    }

    telemetry.beginScene(questionId: question.id, sceneKind: sceneKindToString(question.sceneKind));

    await add(RectangleComponent(size: gameSize, paint: Paint()..color = Colors.white, priority: -2000));

    final scale = math.min(gameSize.x / payload.logicalSize.w, gameSize.y / payload.logicalSize.h);
    final offset = Vector2(
      (gameSize.x - payload.logicalSize.w * scale) / 2,
      (gameSize.y - payload.logicalSize.h * scale) / 2,
    );

    Vector2 toWorld(double x, double y) => Vector2(offset.x + x * scale, offset.y + y * scale);

    final imagePaths = payload.images;
    final accepted = payload.answerRule?.acceptedPieceIds;
    _acceptedPieceIds = (accepted == null || accepted.isEmpty) ? null : accepted.toSet();

    await onBuildQuestionUi(
      payload: payload,
      scale: scale,
      worldOffset: offset,
      toWorld: toWorld,
    );

    for (final s in payload.slots) {
      if (renderSlotImagesFromPayload) {
        await add(
          _SlotView(
            slot: s,
            imagePaths: imagePaths,
            position: toWorld(s.x, s.y),
            size: Vector2(s.w * scale, s.h * scale),
          ),
        );
      }

      if (s.isDropTarget) {
        final hitRect = _dropHitRectWorld(s, offset, scale);
        final hitPos = Vector2(hitRect.left, hitRect.top);
        final hitSize = Vector2(hitRect.width, hitRect.height);
        await add(
          RectangleComponent(
            position: hitPos,
            size: hitSize,
            priority: 0,
            paint: Paint()
              ..color = _resolveSlotHitboxFillColor(s)
              ..style = PaintingStyle.fill,
          ),
        );
        await add(
          RectangleComponent(
            position: hitPos,
            size: hitSize,
            priority: 0,
            paint: Paint()
              ..color = _resolveSlotHitboxStrokeColor(s)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          ),
        );
      }
    }

    final total = payload.pieces.length;
    final acceptedCount = _acceptedPieceIds?.length ?? 0;
    final fallbackTarget = _acceptedPieceIds == null ? total : acceptedCount;
    _requiredCorrectCount = (payload.answerRule?.requiredCorrectCount ?? fallbackTarget).clamp(1, total);
    final snapOffsets = payload.snapCenterOffsetsLogical ?? _kDefaultSnapCenterOffsetsLogical;
    _pieceViews.clear();
    for (final p in payload.pieces) {
      final pv = _PieceView(
        piece: p,
        slots: payload.slots,
        imagePaths: imagePaths,
        layoutScale: scale,
        worldOffset: offset,
        snapCenterOffsetsLogical: snapOffsets,
        isPieceAcceptedForDrop: _isPieceAcceptedForDrop,
        position: toWorld(p.x, p.y),
        size: Vector2(p.w * scale, p.h * scale),
        requiredCorrectCount: _requiredCorrectCount,
        telemetry: telemetry,
        onRequestSfx: onRequestSfx,
        onPlacedCorrectly: _onPlaced,
        consumeSnapOrderForSlot: _consumeSnapOrder,
        onPieceDragBegan: _onPieceDragBegan,
        onAnyPieceDragEnded: _onAnyPieceDragEnded,
        onIdleHintFinished: _resetIdleAfterHint,
      );
      _pieceViews.add(pv);
      await add(pv);
    }
  }

  bool _isPieceAcceptedForDrop(String pieceId) {
    final accepted = _acceptedPieceIds;
    if (accepted == null || accepted.isEmpty) return true;
    return accepted.contains(pieceId);
  }

  void _onPlaced(String pieceId, int requiredCorrectCount) {
    _placed.add(pieceId);
    if (_placed.length >= requiredCorrectCount) {
      telemetry.completeScene(result: 'success');
      onSceneCompleted?.call();
    }
  }

  /// 문항 씬에서 imageKey 기반으로 슬롯/배경 이미지를 직접 배치할 때 사용.
  @protected
  Future<void> addSceneImageByKey({
    required String? imageKey,
    required Map<String, String> imagePaths,
    required Vector2 position,
    required Vector2 size,
    int priority = -1,
  }) async {
    await add(
      _SlotView(
        slot: DragDropSlot(id: '_custom_$imageKey', x: 0, y: 0, w: 1, h: 1, imageKey: imageKey),
        imagePaths: imagePaths,
        position: position,
        size: size,
      )..priority = priority,
    );
  }
}

class _SlotView extends PositionComponent {
  _SlotView({required this.slot, required this.imagePaths, required super.position, required super.size})
    : super(priority: -1);

  final DragDropSlot slot;
  final Map<String, String> imagePaths;

  @override
  Future<void> onLoad() async {
    final key = slot.imageKey;
    final path = (key != null && imagePaths.containsKey(key)) ? imagePaths[key] : null;

    if (path != null && path.isNotEmpty) {
      try {
        final game = findGame()!;
        final img = await _loadPayloadImage(game, path);
        await add(SpriteComponent(sprite: Sprite(img), size: size));
      } catch (_) {
        await _addFillFallback();
      }
    } else {
      await _addFillFallback();
    }
  }

  Future<void> _addFillFallback() async {
    await add(
      RectangleComponent(
        size: size,
        paint: Paint()
          ..color = const Color(0x33FFFFFF)
          ..style = PaintingStyle.fill,
      ),
    );
  }
}

class _PieceView extends PositionComponent with DragCallbacks {
  static const int _kPieceBasePriority = 1;
  static const int _kPieceDraggingPriority = 1000;

  _PieceView({
    required this.piece,
    required this.slots,
    required this.imagePaths,
    required this.layoutScale,
    required this.worldOffset,
    required this.snapCenterOffsetsLogical,
    required this.requiredCorrectCount,
    required this.isPieceAcceptedForDrop,
    required this.telemetry,
    required super.position,
    required super.size,
    this.onRequestSfx,
    required this.onPlacedCorrectly,
    required this.consumeSnapOrderForSlot,
    required this.onPieceDragBegan,
    required this.onAnyPieceDragEnded,
    required this.onIdleHintFinished,
  }) : super(priority: _kPieceBasePriority);

  final DragDropPiece piece;
  final List<DragDropSlot> slots;
  final Map<String, String> imagePaths;
  final double layoutScale;
  final Vector2 worldOffset;
  final List<DragDropSnapOffset> snapCenterOffsetsLogical;
  final int requiredCorrectCount;
  final bool Function(String pieceId) isPieceAcceptedForDrop;
  final TelemetryRecorder telemetry;
  final void Function(String sfxId)? onRequestSfx;
  final void Function(String pieceId, int totalPieces) onPlacedCorrectly;
  final int Function(String slotId) consumeSnapOrderForSlot;
  final void Function(_PieceView active) onPieceDragBegan;
  final void Function() onAnyPieceDragEnded;
  final void Function() onIdleHintFinished;

  bool _locked = false;
  bool _countedFirst = false;
  late Vector2 _homePosition;
  bool _isDragging = false;
  bool _shakeActive = true;
  bool _inIdleHint = false;
  double _hintElapsed = 0;

  bool get isLocked => _locked;
  bool get isDragging => _isDragging;
  bool get inIdleHint => _inIdleHint;

  void cancelIdleHint() {
    if (!_inIdleHint) return;
    _inIdleHint = false;
    _hintElapsed = 0;
    angle = 0;
  }

  void startIdleHint() {
    if (_locked || _isDragging || _inIdleHint) return;
    _inIdleHint = true;
    _hintElapsed = 0;
    _shakeActive = false;
  }

  @override
  Future<void> onLoad() async {
    anchor = Anchor.center;
    position.add(size / 2);
    _homePosition = position.clone();

    final key = piece.imageKey;
    final path = (key != null && imagePaths.containsKey(key)) ? imagePaths[key] : null;

    if (path != null && path.isNotEmpty) {
      try {
        final game = findGame()!;
        final img = await _loadPayloadImage(game, path);
        await add(SpriteComponent(sprite: Sprite(img), size: size));
      } catch (_) {
        await _addRectangleFallback();
      }
    } else {
      await _addRectangleFallback();
    }
  }

  Future<void> _addRectangleFallback() async {
    await add(RectangleComponent(size: size, paint: Paint()..color = const Color(0xFF4A90D9)));
  }

  void onPeerDragStarted() {
    cancelIdleHint();
    _shakeActive = false;
    if (!_locked) {
      position.setFrom(_homePosition);
    }
  }

  void tryResumeIdleShake() {
    if (_locked) return;
    if (_isDragging) return;
    _shakeActive = true;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_locked) return;

    if (_inIdleHint) {
      _hintElapsed += dt;
      if (_hintElapsed >= _kIdleHintDurationSeconds) {
        angle = 0;
        _inIdleHint = false;
        _hintElapsed = 0;
        onIdleHintFinished();
      } else {
        final u = (_hintElapsed / _kIdleHintDurationSeconds).clamp(0.0, 1.0);
        if (u < 0.5) {
          final t = _easeInOutSmooth(u / 0.5);
          angle = _kIdleHintMaxTurnRadians * t;
        } else {
          final t = _easeInOutSmooth((u - 0.5) / 0.5);
          angle = _kIdleHintMaxTurnRadians * (1.0 - t);
        }
      }
      return;
    }

    if (_isDragging) return;
    if (!_shakeActive) {
      if (!_locked) {
        position.setFrom(_homePosition);
        angle = 0;
      }
      return;
    }
    position.setFrom(_homePosition);
    angle = 0;
  }

  @override
  bool containsLocalPoint(Vector2 point) {
    return point.x >= 0 && point.y >= 0 && point.x <= size.x && point.y <= size.y;
  }

  @override
  void onDragStart(DragStartEvent event) {
    if (_locked) return;
    cancelIdleHint();
    _isDragging = true;
    priority = _kPieceDraggingPriority;
    _shakeActive = false;
    onPieceDragBegan(this);
    super.onDragStart(event);
    if (!_countedFirst) {
      _countedFirst = true;
      telemetry.recordFirstInteraction();
    }
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (_locked) return;
    position += event.localDelta;
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    _isDragging = false;
    priority = _kPieceBasePriority;
    try {
      if (_locked) return;
      final pieceCenter = absoluteCenter;
      DragDropSlot? target;
      for (final s in slots) {
        if (s.id == piece.targetSlotId) {
          target = s;
          break;
        }
      }
      if (target == null) return;

      final hitRect = _dropHitRectWorld(target, worldOffset, layoutScale);
      if (!hitRect.contains(Offset(pieceCenter.x, pieceCenter.y))) {
        position.setFrom(_homePosition);
        telemetry.recordIncorrectInteraction();
        _shakeActive = true;
        return;
      }
      if (!isPieceAcceptedForDrop(piece.id)) {
        position.setFrom(_homePosition);
        telemetry.recordIncorrectInteraction();
        _shakeActive = true;
        return;
      }

      final order = consumeSnapOrderForSlot(target.id);
      final snapList = snapCenterOffsetsLogical;
      final extra = snapList[order.clamp(0, snapList.length - 1)];
      final logicalCx = target.x + target.w / 2 + target.snapCenterShiftDx + extra.dx;
      final logicalCy = target.y + target.h / 2 + target.snapCenterShiftDy + extra.dy;
      final snapCenter = worldOffset + Vector2(logicalCx * layoutScale, logicalCy * layoutScale);
      position.setFrom(snapCenter);
      final snapScale = piece.snapScale;
      if (snapScale > 0 && snapScale != 1) {
        scale = Vector2.all(snapScale);
      }
      _homePosition = position.clone();
      _locked = true;
      _shakeActive = false;
      telemetry.recordCorrectInteraction();
      onPlacedCorrectly(piece.id, requiredCorrectCount);
    } finally {
      onAnyPieceDragEnded();
    }
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    _isDragging = false;
    priority = _kPieceBasePriority;
    if (!_locked) {
      position.setFrom(_homePosition);
      _shakeActive = true;
    }
    onAnyPieceDragEnded();
  }
}
