import 'package:flutter_package_montessori2/src/models/drag_drop_payload.dart';
import 'package:flutter_package_montessori2/src/models/question_header.dart';
import 'package:flutter_package_montessori2/src/models/scene_kind.dart';

/// 단일 문항.
class Question {
  const Question({
    required this.id,
    required this.sceneKind,
    required this.header,
    required this.payload,
  });

  final String id;
  final SceneKind sceneKind;
  final QuestionHeader header;
  final Map<String, dynamic> payload;

  DragDropItemToSlotsPayload? get dragDropPayload {
    if (sceneKind != SceneKind.dragDropItemToSlots) return null;
    return DragDropItemToSlotsPayload.fromJson(payload);
  }

  /// 문항 전용 SFX (`payload.sfxById`). 문항 진입 시 컨트롤러가 오디오 서비스에 바인딩한다.
  Map<String, String> get sfxBindings {
    final raw = payload['sfxById'];
    if (raw is! Map) return const {};
    final out = <String, String>{};
    for (final entry in raw.entries) {
      final k = entry.key;
      final v = entry.value;
      if (k is String && v is String && k.isNotEmpty && v.isNotEmpty) {
        out[k] = v;
      }
    }
    return Map<String, String>.unmodifiable(out);
  }

  factory Question.fromJson(Map<String, dynamic> json) {
    final kind = sceneKindFromString(json['sceneKind'] as String? ?? '');
    return Question(
      id: json['id'] as String,
      sceneKind: kind,
      header: QuestionHeader.fromJson(
        json['header'] as Map<String, dynamic>? ?? const {},
      ),
      payload: Map<String, dynamic>.from(
        json['payload'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sceneKind': sceneKindToString(sceneKind),
        'header': header.toJson(),
        'payload': payload,
      };
}
