/// 슬롯 **중심** 기준 논리 좌표 오프셋(연속 스냅 순서 0, 1, …).
class DragDropSnapOffset {
  const DragDropSnapOffset({required this.dx, required this.dy});
  final double dx;
  final double dy;
}

class DragDropAnswerRule {
  const DragDropAnswerRule({
    required this.acceptedPieceIds,
    this.requiredCorrectCount,
  });

  final List<String> acceptedPieceIds;
  final int? requiredCorrectCount;

  factory DragDropAnswerRule.fromJson(Map<String, dynamic> json) {
    final rawAccepted = json['acceptedPieceIds'];
    final out = <String>[];
    if (rawAccepted is List) {
      for (final e in rawAccepted) {
        if (e is String && e.isNotEmpty) {
          out.add(e);
        }
      }
    }
    final rawCount = json['requiredCorrectCount'];
    return DragDropAnswerRule(
      acceptedPieceIds: List<String>.unmodifiable(out),
      requiredCorrectCount: rawCount is num ? rawCount.toInt() : null,
    );
  }
}

List<DragDropSnapOffset>? _parseSnapCenterOffsetsLogical(Map<String, dynamic> json) {
  final raw = json['snapCenterOffsetsLogical'];
  if (raw is! List || raw.isEmpty) return null;
  final out = <DragDropSnapOffset>[];
  for (final e in raw) {
    if (e is! Map<String, dynamic>) continue;
    out.add(
      DragDropSnapOffset(
        dx: (e['dx'] as num).toDouble(),
        dy: (e['dy'] as num).toDouble(),
      ),
    );
  }
  return out.isEmpty ? null : List<DragDropSnapOffset>.unmodifiable(out);
}

int? _parseColorValue(dynamic raw) {
  if (raw is num) {
    return raw.toInt();
  }
  if (raw is! String) {
    return null;
  }
  final trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  final hex = trimmed.startsWith('#') ? trimmed.substring(1) : trimmed;
  if (hex.length == 6) {
    final rgb = int.tryParse(hex, radix: 16);
    return rgb == null ? null : (0xFF000000 | rgb);
  }
  if (hex.length == 8) {
    return int.tryParse(hex, radix: 16);
  }
  return null;
}

/// `dragDropItemToSlots`용 payload.
class DragDropLogicalSize {
  const DragDropLogicalSize({required this.w, required this.h});
  final double w;
  final double h;

  factory DragDropLogicalSize.fromJson(Map<String, dynamic> json) {
    return DragDropLogicalSize(
      w: (json['w'] as num).toDouble(),
      h: (json['h'] as num).toDouble(),
    );
  }
}

class DragDropSlot {
  const DragDropSlot({
    required this.id,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    this.imageKey,
    this.hitExtendTop = 0,
    this.hitHorizontalInset = 140,
    this.hitExtendBottom = -152,
    this.hitLogicalTopMin = 12,
    this.hitCenterShiftDx = 0,
    this.hitboxColorValue,
    this.isDropTarget = true,
    this.snapCenterShiftDx = 0,
    this.snapCenterShiftDy = 0,
  });

  final String id;
  final double x;
  final double y;
  final double w;
  final double h;
  final String? imageKey;

  /// 드롭 판정용으로, 시각적 슬롯(`y`~`y+h`)의 **아래변은 그대로** 두고 위로만 확장하는 논리 높이(px).
  final double hitExtendTop;
  final double hitHorizontalInset;
  final double hitExtendBottom;
  final double hitLogicalTopMin;
  final double hitCenterShiftDx;
  final int? hitboxColorValue;
  final bool isDropTarget;

  /// 스냅 시 `x + w/2`, `y + h/2`에 더한다. 이미지 안에서 접시 도형이 비대칭일 때(논리 px).
  final double snapCenterShiftDx;
  final double snapCenterShiftDy;

  factory DragDropSlot.fromJson(Map<String, dynamic> json) {
    final extend = json['hitExtendTop'];
    final inset = json['hitHorizontalInset'];
    final extendBottom = json['hitExtendBottom'];
    final topMin = json['hitLogicalTopMin'];
    final hitCenterShiftDx = json['hitCenterShiftDx'];
    final hitboxColorValue = _parseColorValue(json['hitboxColorValue'] ?? json['hitboxColor']);
    final isDropTarget = json['isDropTarget'];
    final shiftDx = json['snapCenterShiftDx'];
    final shiftDy = json['snapCenterShiftDy'];
    return DragDropSlot(
      id: json['id'] as String,
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      w: (json['w'] as num).toDouble(),
      h: (json['h'] as num).toDouble(),
      imageKey: json['imageKey'] as String?,
      hitExtendTop: extend is num ? extend.toDouble() : 0,
      hitHorizontalInset: inset is num ? inset.toDouble() : 140,
      hitExtendBottom: extendBottom is num ? extendBottom.toDouble() : -152,
      hitLogicalTopMin: topMin is num ? topMin.toDouble() : 12,
      hitCenterShiftDx: hitCenterShiftDx is num ? hitCenterShiftDx.toDouble() : 0,
      hitboxColorValue: hitboxColorValue,
      isDropTarget: isDropTarget is bool ? isDropTarget : true,
      snapCenterShiftDx: shiftDx is num ? shiftDx.toDouble() : 0,
      snapCenterShiftDy: shiftDy is num ? shiftDy.toDouble() : 0,
    );
  }
}

class DragDropPiece {
  const DragDropPiece({
    required this.id,
    required this.label,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.targetSlotId,
    this.imageKey,
    this.snapScale = 1.0,
  });

  final String id;
  final String label;
  final double x;
  final double y;
  final double w;
  final double h;
  final String targetSlotId;
  final String? imageKey;
  final double snapScale;

  factory DragDropPiece.fromJson(Map<String, dynamic> json) {
    return DragDropPiece(
      id: json['id'] as String,
      label: json['label'] as String? ?? '',
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      w: (json['w'] as num).toDouble(),
      h: (json['h'] as num).toDouble(),
      targetSlotId: json['targetSlotId'] as String,
      imageKey: json['imageKey'] as String?,
      snapScale: json['snapScale'] is num ? (json['snapScale'] as num).toDouble() : 1.0,
    );
  }
}

Map<String, String> _parseImagesMap(Map<String, dynamic> json) {
  final raw = json['images'];
  if (raw is! Map) return const {};
  final out = <String, String>{};
  for (final e in raw.entries) {
    final k = e.key;
    final v = e.value;
    if (k is String && v is String && k.isNotEmpty && v.isNotEmpty) {
      out[k] = v;
    }
  }
  return Map<String, String>.unmodifiable(out);
}

class DragDropItemToSlotsPayload {
  const DragDropItemToSlotsPayload({
    required this.logicalSize,
    required this.slots,
    required this.pieces,
    required this.images,
    this.snapCenterOffsetsLogical,
    this.answerRule,
  });

  final DragDropLogicalSize logicalSize;
  final List<DragDropSlot> slots;
  final List<DragDropPiece> pieces;
  /// 논리 키 → 번들 에셋 경로 (`packages/.../file.png`).
  final Map<String, String> images;

  /// 비어 있으면 씬 기본 스냅 오프셋을 쓴다.
  final List<DragDropSnapOffset>? snapCenterOffsetsLogical;
  final DragDropAnswerRule? answerRule;

  factory DragDropItemToSlotsPayload.fromJson(Map<String, dynamic> json) {
    final slotsJson = json['slots'] as List<dynamic>? ?? const [];
    final piecesJson = json['pieces'] as List<dynamic>? ?? const [];
    return DragDropItemToSlotsPayload(
      logicalSize: DragDropLogicalSize.fromJson(
        json['logicalSize'] as Map<String, dynamic>? ??
            <String, dynamic>{'w': 800, 'h': 600},
      ),
      slots: slotsJson
          .map((e) => DragDropSlot.fromJson(e as Map<String, dynamic>))
          .toList(),
      pieces: piecesJson
          .map((e) => DragDropPiece.fromJson(e as Map<String, dynamic>))
          .toList(),
      images: _parseImagesMap(json),
      snapCenterOffsetsLogical: _parseSnapCenterOffsetsLogical(json),
      answerRule: json['answerRule'] is Map<String, dynamic>
          ? DragDropAnswerRule.fromJson(json['answerRule'] as Map<String, dynamic>)
          : null,
    );
  }
}
