import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_package_montessori2/src/custom/custom_print.dart';
import 'package:flutter_package_montessori2/src/flame/scene_base.dart';
import 'package:flutter_package_montessori2/src/models/scene_kind.dart';

/// DnD 엔진과 동일: 5초 무동작 후 약 1초 힌트.
const double _kIdleHintPauseSeconds = 5.0;
const double _kIdleHintDurationSeconds = 1.0;
const double _kIdleHintMaxTurnRadians = math.pi / 10;

double _easeInOutSmooth(double t) => t * t * (3.0 - 2.0 * t);

Future<ui.Image?> _tryLoadImageForSprite(FlameGame game, List<String> candidatePaths, String logTag) async {
  game.images.prefix = '';
  for (final key in candidatePaths) {
    try {
      final img = await game.images.load(key);
      cprint('[ClickSelectImage][$logTag] 로드 성공: $key');
      return img;
    } catch (e, st) {
      cprint('[ClickSelectImage][$logTag] 로드 실패: $key → $e');
      cprint('[ClickSelectImage][$logTag] stack: $st');
    }
  }
  cprint('[ClickSelectImage][$logTag] 모든 후보 실패');
  return null;
}

/// 클릭 선택 공용 엔진. 문항별 레이아웃·정답 연출은 [onMountClickSelectContent]·[onCorrectAnswerCelebration]에서 구현.
abstract class ClickSelectEngineScene extends SceneBase {
  ClickSelectEngineScene({
    required super.question,
    required super.telemetry,
    required this.gameSize,
    super.onRequestSfx,
    super.onSceneCompleted,
  });

  final Vector2 gameSize;

  /// Q01 DnD와 동일한 설계면(letterbox).
  static const double designW = 900;
  static const double designH = 520;

  double _layoutScale = 1;
  Vector2 _worldOffset = Vector2.zero();

  double get layoutScale => _layoutScale;
  Vector2 get worldOffset => _worldOffset;

  /// 설계면 중심 기준 델타(logical) → 월드 좌표(앵커 center용 위치).
  Vector2 toWorldFromCenter(double dx, double dy) {
    return _worldOffset + Vector2((designW * 0.5 + dx) * _layoutScale, (designH * 0.5 + dy) * _layoutScale);
  }

  Vector2 scaledLogicalSize(double lw, double lh) => Vector2(lw * _layoutScale, lh * _layoutScale);

  Color get canvasBackgroundColor => const Color(0xFFFFFFFF);

  /// 정답 선택 인덱스(0 기준).
  int get correctChoiceIndex;

  void _recomputeLayout() {
    _layoutScale = math.min(gameSize.x / designW, gameSize.y / designH);
    _worldOffset = Vector2(
      (gameSize.x - designW * _layoutScale) / 2,
      (gameSize.y - designH * _layoutScale) / 2,
    );
  }

  final List<PositionComponent> _idleRotateTargets = <PositionComponent>[];

  /// 유휴 시 살짝 기울일 대상(문제 칩·보기 등). 앵커 center 권장.
  void registerIdleRotateTarget(PositionComponent c) => _idleRotateTargets.add(c);

  double _idleSeconds = 0;
  bool _inIdleHint = false;
  double _hintElapsed = 0;
  bool _locked = false;
  bool _wrongAnimating = false;
  bool _firstTapRecorded = false;

  bool get isInputLocked => _locked || _wrongAnimating;

  void resetIdleTimer() {
    _idleSeconds = 0;
    if (_inIdleHint) {
      _inIdleHint = false;
      _hintElapsed = 0;
      for (final c in _idleRotateTargets) {
        c.angle = 0;
      }
    }
  }

  Future<void> onMountClickSelectContent();

  /// 정답 탭 이후 연출(끝나면 엔진이 텔레메트리·콜백 처리).
  Future<void> onCorrectAnswerCelebration();

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    telemetry.beginScene(questionId: question.id, sceneKind: sceneKindToString(question.sceneKind));
    _recomputeLayout();
    await add(
      RectangleComponent(
        size: gameSize,
        paint: Paint()..color = canvasBackgroundColor,
        priority: -2000,
      ),
    );
    await onMountClickSelectContent();
    cprint('[ClickSelectEngine] onLoad 완료 id=${question.id}');
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_locked) return;

    if (_inIdleHint) {
      _hintElapsed += dt;
      if (_hintElapsed >= _kIdleHintDurationSeconds) {
        for (final c in _idleRotateTargets) {
          c.angle = 0;
        }
        _inIdleHint = false;
        _hintElapsed = 0;
        _idleSeconds = 0;
      } else {
        final u = (_hintElapsed / _kIdleHintDurationSeconds).clamp(0.0, 1.0);
        double angle;
        if (u < 0.5) {
          final t = _easeInOutSmooth(u / 0.5);
          angle = _kIdleHintMaxTurnRadians * t;
        } else {
          final t = _easeInOutSmooth((u - 0.5) / 0.5);
          angle = _kIdleHintMaxTurnRadians * (1.0 - t);
        }
        for (final c in _idleRotateTargets) {
          c.angle = angle;
        }
      }
      return;
    }

    _idleSeconds += dt;
    if (_idleSeconds >= _kIdleHintPauseSeconds) {
      _idleSeconds = 0;
      _inIdleHint = true;
      _hintElapsed = 0;
    }
  }

  void onChoiceTapped(int index) {
    if (isInputLocked) return;
    resetIdleTimer();
    if (!_firstTapRecorded) {
      _firstTapRecorded = true;
      telemetry.recordFirstInteraction();
    }
    if (index == correctChoiceIndex) {
      _locked = true;
      unawaited(_runCorrectFlow());
    } else {
      unawaited(_runWrongFlow(index));
    }
  }

  Future<void> _runWrongFlow(int index) async {
    _wrongAnimating = true;
    try {
      onRequestSfx?.call('wrong');
    } catch (_) {}
    await onWrongChoiceAnimation(index);
    _wrongAnimating = false;
  }

  Future<void> _runCorrectFlow() async {
    try {
      onRequestSfx?.call('correct');
    } catch (_) {}
    try {
      await onCorrectAnswerCelebration();
    } catch (e, st) {
      cprint('[ClickSelectEngine] onCorrectAnswerCelebration 오류: $e\n$st');
    }
    telemetry.completeScene(result: 'success');
    onSceneCompleted?.call();
  }

  /// 오답 탭 시. 기본은 가로 흔들림.
  Future<void> onWrongChoiceAnimation(int wrongIndex);

  /// [ClickSelectChoiceTile]이 흔들릴 때 사용.
  static Future<void> shakeHorizontally(PositionComponent target, double layoutScale) async {
    Future<void> nudge(Vector2 delta, double sec) {
      final done = Completer<void>();
      target.add(
        MoveEffect.by(
          delta,
          EffectController(duration: sec, curve: Curves.easeInOut),
          onComplete: done.complete,
        ),
      );
      return done.future;
    }

    final s = layoutScale;
    await nudge(Vector2(14 * s, 0), 0.07);
    await nudge(Vector2(-28 * s, 0), 0.08);
    await nudge(Vector2(22 * s, 0), 0.08);
    await nudge(Vector2(-8 * s, 0), 0.06);
  }
}

/// 후보 경로 중 첫 로드 성공 시 스프라이트, 실패 시 색 사각.
class ClickSelectImageChip extends PositionComponent {
  ClickSelectImageChip({
    required Vector2 position,
    required Vector2 size,
    required this.imageCandidatePaths,
    required this.assetDebugLabel,
    required this.fallbackColor,
    Anchor anchor = Anchor.center,
  }) : super(position: position, size: size, anchor: anchor);

  final List<String> imageCandidatePaths;
  final String assetDebugLabel;
  final Color fallbackColor;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final game = findGame()!;
    final img = await _tryLoadImageForSprite(game, imageCandidatePaths, assetDebugLabel);
    if (!isMounted) return;
    if (img != null) {
      // 부모 앵커가 center일 때 자식을 중심에 고정(DnD 슬롯과 동등한 시각 기준).
      await add(
        SpriteComponent(
          sprite: Sprite(img),
          position: size / 2,
          size: size,
          anchor: Anchor.center,
        ),
      );
      cprint('[ClickSelectImageChip][$assetDebugLabel] 스프라이트 추가');
    } else {
      await add(
        RectangleComponent(
          position: size / 2,
          size: size,
          anchor: Anchor.center,
          paint: Paint()..color = fallbackColor,
        ),
      );
      cprint('[ClickSelectImageChip][$assetDebugLabel] 폴백 사각');
    }
  }
}

/// 탭 가능한 보기 타일.
class ClickSelectChoiceTile extends PositionComponent with TapCallbacks {
  ClickSelectChoiceTile({
    required this.engine,
    required this.choiceIndex,
    required Vector2 position,
    required Vector2 size,
    required this.imageCandidatePaths,
    required this.assetDebugLabel,
    required this.fallbackColor,
    Anchor anchor = Anchor.center,
  }) : super(position: position, size: size, anchor: anchor);

  final ClickSelectEngineScene engine;
  final int choiceIndex;
  final List<String> imageCandidatePaths;
  final String assetDebugLabel;
  final Color fallbackColor;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final game = findGame()!;
    final img = await _tryLoadImageForSprite(game, imageCandidatePaths, assetDebugLabel);
    if (!isMounted) return;
    if (img != null) {
      await add(
        SpriteComponent(
          sprite: Sprite(img),
          position: size / 2,
          size: size,
          anchor: Anchor.center,
        ),
      );
    } else {
      await add(
        RectangleComponent(
          position: size / 2,
          size: size,
          anchor: Anchor.center,
          paint: Paint()..color = fallbackColor,
        ),
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (engine.isInputLocked) return;
    engine.onChoiceTapped(choiceIndex);
    super.onTapDown(event);
  }

  @override
  bool containsLocalPoint(Vector2 point) {
    final hw = size.x * 0.5;
    final hh = size.y * 0.5;
    return point.x >= -hw && point.x <= hw && point.y >= -hh && point.y <= hh;
  }
}
