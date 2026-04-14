import 'package:flutter_package_montessori2/src/models/telemetry_snapshot.dart';

/// 문항 단위 텔레메트리 기록기.
///
/// 정책: `restartCurrentQuestion` 시 `beginScene`부터 다시 호출하고,
/// 반응시간·오답 카운트 등은 새 기록 주기로 초기화하는 것을 권장.
class TelemetryRecorder {
  TelemetryRecorder();

  DateTime? _sceneStartedAt;
  DateTime? _firstInteractionAt;
  DateTime? _firstCorrectAt;
  int _incorrectCount = 0;
  int _correctCount = 0;
  int _correctAnimationDurationMs = 0;
  bool _sceneCompleted = false;
  bool _finalized = false;

  final TelemetrySnapshot _snapshot = {};

  void beginScene({required String questionId, required String sceneKind}) {
    _sceneStartedAt = DateTime.now();
    _firstInteractionAt = null;
    _firstCorrectAt = null;
    _incorrectCount = 0;
    _correctCount = 0;
    _correctAnimationDurationMs = 0;
    _sceneCompleted = false;
    _finalized = false;
    _snapshot
      ..clear()
      ..['questionId'] = questionId
      ..['sceneKind'] = sceneKind
      ..['startedAt'] = _sceneStartedAt!.toIso8601String()
      ..['incorrectCount'] = 0
      ..['correctCount'] = 0;
  }

  void recordFirstInteraction() {
    _firstInteractionAt ??= DateTime.now();
    _snapshot['firstInteractionAt'] = _firstInteractionAt!.toIso8601String();
    if (_sceneStartedAt != null) {
      _snapshot['reactionTimeMs'] =
          _firstInteractionAt!.difference(_sceneStartedAt!).inMilliseconds;
    }
  }

  void recordIncorrectInteraction() {
    recordFirstInteraction();
    _incorrectCount += 1;
    _snapshot['incorrectCount'] = _incorrectCount;
  }

  void recordCorrectInteraction() {
    recordFirstInteraction();
    _correctCount += 1;
    _snapshot['correctCount'] = _correctCount;
    _firstCorrectAt ??= DateTime.now();
    _snapshot['firstCorrectAt'] = _firstCorrectAt!.toIso8601String();
    if (_sceneStartedAt != null) {
      _snapshot['reactionTimeMs'] = _firstCorrectAt!.difference(_sceneStartedAt!).inMilliseconds;
    }
  }

  void setCorrectAnimationDurationMs(int ms) {
    _correctAnimationDurationMs = ms < 0 ? 0 : ms;
    _snapshot['correctAnimationDurationMs'] = _correctAnimationDurationMs;
  }

  int computeScoreFromIncorrect() {
    return _incorrectCount >= 4 ? 0 : 1;
  }

  void completeScene({String? result}) {
    if (_sceneCompleted) return;
    _sceneCompleted = true;
    final end = DateTime.now();
    _snapshot['completedAt'] = end.toIso8601String();
    if (result != null) {
      _snapshot['result'] = result;
    }
  }

  void finalizeAt(DateTime endAt) {
    if (_finalized) return;
    _finalized = true;
    _snapshot['finalizedAt'] = endAt.toIso8601String();
    if (_sceneStartedAt != null) {
      final raw = endAt.difference(_sceneStartedAt!).inMilliseconds;
      final elapsed = (raw - _correctAnimationDurationMs).clamp(0, 1 << 31);
      _snapshot['elapsedTimeMs'] = elapsed;
      // 하위 호환: 기존 UI/로직이 totalDurationMs를 읽어도 동일 값 제공.
      _snapshot['totalDurationMs'] = elapsed;
    }
    _snapshot['score'] = computeScoreFromIncorrect();
  }

  TelemetrySnapshot snapshot() => Map<String, Object?>.from(_snapshot);
}
