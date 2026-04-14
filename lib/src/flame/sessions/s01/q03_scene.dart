import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:flutter_package_montessori2/src/custom/custom_print.dart';
import 'package:flutter_package_montessori2/src/flame/scene_base.dart';
import 'package:flutter_package_montessori2/src/models/scene_kind.dart';

/// 1차시 q03: 상단 원 + 하단 원기둥 3종 탭 선택(정답 = 왼쪽 big).
/// 공통 클릭 엔진 없이 [SceneBase]에서 rootBundle 로드/입력/연출을 직접 처리한다.
class S01Q03Scene extends SceneBase {
  S01Q03Scene({
    required super.question,
    required super.telemetry,
    required Vector2 gameSize,
    super.onRequestSfx,
    super.onSceneCompleted,
  }) : _gameSize = gameSize.clone();

  final Vector2 _gameSize;

  static const String _pkgPrefix = 'packages/flutter_package_montessori2/assets/images/s_01/';
  static const String _appPrefix = 'assets/images/s_01/';

  static List<String> _assetKeys(String stem) => <String>['$_pkgPrefix$stem.webp', '$_appPrefix$stem.webp'];

  static const double _designW = 900;
  static const double _designH = 520;
  // 상단/하단 전체를 함께 살짝 위로 올린다.
  static const double _dyCircle = -124;
  static const double _dyChoiceRow = 124;
  static const double _gapLogical = 104;
  static const double _w0 = 170;
  static const double _w1 = 60;
  static const double _w2 = 120;
  static const double _lwCircle = 168;
  static const double _lhCircle = 168;
  static const int _correctIndex = 0;

  static const double _kIdlePause = 5.0;
  static const double _kIdleHintDur = 1.0;
  static const double _kIdleMaxRad = math.pi / 10;
  static const double _kWrongWobbleDur = 0.32;
  static const double _kWrongWobbleMaxRad = math.pi / 36;
  static const double _kCorrectStartSec = 0.38;
  static const double _kCorrectMoveDurSec = 1.5;
  static const double _kCorrectHoldAfterMoveSec = 0.5;

  static const List<double> _choiceWidthsLogical = <double>[_w0, _w1, _w2];
  static const List<double> _choiceHeightsLogical = <double>[196, 196, 236];

  double _scale = 1;
  Vector2 _offset = Vector2.zero();
  final List<Vector2> _choiceCenters = <Vector2>[Vector2.zero(), Vector2.zero(), Vector2.zero()];
  Vector2 _circleCenterWorld = Vector2.zero();

  ui.Image? _imgCircle;
  ui.Image? _imgBig;
  ui.Image? _imgSmall;
  ui.Image? _imgMid;

  double _idleSec = 0;
  bool _inIdleHint = false;
  double _hintElapsed = 0;
  double _idleAngle = 0;

  bool _locked = false;
  bool _wrongBusy = false;
  bool _firstTap = false;

  int? _shakeIndex;
  double _shakeT = 0;

  double? _celebrateT;
  bool _celebrateCompleted = false;

  final Paint _backgroundPaint = Paint()..color = const Color(0xFFE3F2FD);
  final Paint _fallbackPaint = Paint()..color = const Color(0xFF90CAF9);
  final Paint _imagePaint = Paint()
    ..filterQuality = FilterQuality.low
    ..isAntiAlias = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    telemetry.beginScene(questionId: question.id, sceneKind: sceneKindToString(question.sceneKind));
    _recomputeLayout();
    await _loadImages();
    await add(_Q03TouchLayer(host: this, size: _gameSize));
    cprint('[S01Q03Scene] onLoad 완료 (rootBundle + instantiateImageCodec)');
  }

  void _recomputeLayout() {
    _scale = math.min(_gameSize.x / _designW, _gameSize.y / _designH);
    _offset = Vector2((_gameSize.x - _designW * _scale) / 2, (_gameSize.y - _designH * _scale) / 2);
    _rebuildLayoutCache();
  }

  void _rebuildLayoutCache() {
    const rowW = _w0 + _w1 + _w2 + 2 * _gapLogical;
    final rowLeft = (_designW - rowW) / 2;
    final cx0 = rowLeft + _w0 * 0.5 - _designW * 0.5;
    final cx1 = cx0 + _w0 * 0.5 + _gapLogical + _w1 * 0.5;
    final cx2 = cx1 + _w1 * 0.5 + _gapLogical + _w2 * 0.5;
    _choiceCenters[0] = _toWorld(cx0, _dyChoiceRow);
    _choiceCenters[1] = _toWorld(cx1, _dyChoiceRow);
    _choiceCenters[2] = _toWorld(cx2, _dyChoiceRow);
    _circleCenterWorld = _toWorld(0, _dyCircle);
  }

  Vector2 _toWorld(double dx, double dy) {
    return _offset + Vector2((_designW * 0.5 + dx) * _scale, (_designH * 0.5 + dy) * _scale);
  }

  Future<ui.Image?> _loadOne(List<String> keys, String tag) async {
    final game = findGame();
    if (game == null) {
      cprint('[S01Q03Scene][$tag] 실패: game 인스턴스를 찾지 못함');
      return null;
    }
    game.images.prefix = '';
    for (final key in keys) {
      try {
        final frame = await game.images.load(key);
        cprint('[S01Q03Scene][$tag] 로드 성공: $key');
        return frame;
      } catch (e) {
        cprint('[S01Q03Scene][$tag] 실패: $key → $e');
      }
    }
    return null;
  }

  Future<void> _loadImages() async {
    final loaded = await Future.wait<ui.Image?>([
      _loadOne(_assetKeys('image_03_circle'), 'circle'),
      _loadOne(_assetKeys('image_03_cylinder_big'), 'big'),
      _loadOne(_assetKeys('image_03_cylinder_small'), 'small'),
      _loadOne(_assetKeys('image_03_cylinder_mid'), 'mid'),
    ]);
    _imgCircle = loaded[0];
    _imgBig = loaded[1];
    _imgSmall = loaded[2];
    _imgMid = loaded[3];
  }

  ui.Image? _choiceImageAt(int i) {
    switch (i) {
      case 0:
        return _imgBig;
      case 1:
        return _imgSmall;
      default:
        return _imgMid;
    }
  }

  int? _hitChoiceIndex(Vector2 local) {
    final p = Offset(local.x, local.y);
    for (var i = 0; i < 3; i++) {
      final c = _choiceCenters[i];
      final w = _choiceWidthsLogical[i] * _scale;
      final h = _choiceHeightsLogical[i] * _scale;
      final r = Rect.fromCenter(center: Offset(c.x, c.y), width: w, height: h);
      if (r.contains(p)) return i;
    }
    return null;
  }

  void handleTap(Vector2 local) {
    if (_locked || _wrongBusy || _celebrateT != null) return;
    final idx = _hitChoiceIndex(local);
    if (idx == null) return;

    _idleSec = 0;
    if (_inIdleHint) {
      _inIdleHint = false;
      _hintElapsed = 0;
      _idleAngle = 0;
    }

    if (!_firstTap) {
      _firstTap = true;
      telemetry.recordFirstInteraction();
    }

    if (idx == _correctIndex) {
      _locked = true;
      telemetry.recordCorrectInteraction();
      final correctAnimMs = ((_kCorrectStartSec + _kCorrectMoveDurSec + _kCorrectHoldAfterMoveSec) * 1000).round();
      telemetry.setCorrectAnimationDurationMs(correctAnimMs);
      try {
        onRequestSfx?.call('correct');
      } catch (_) {}
      _celebrateT = 0;
      _celebrateCompleted = false;
      return;
    }

    telemetry.recordIncorrectInteraction();
    try {
      onRequestSfx?.call('wrong');
    } catch (_) {}
    _shakeIndex = idx;
    _shakeT = 0;
    _wrongBusy = true;
  }

  double _easeInOutSmooth(double t) => t * t * (3.0 - 2.0 * t);

  @override
  void update(double dt) {
    super.update(dt);
    if (_wrongBusy && _shakeIndex != null) {
      _shakeT += dt;
      if (_shakeT >= _kWrongWobbleDur) {
        _wrongBusy = false;
        _shakeIndex = null;
        _shakeT = 0;
      }
    }

    if (_celebrateT != null && !_celebrateCompleted) {
      _celebrateT = _celebrateT! + dt;
      final doneAt = _kCorrectStartSec + _kCorrectMoveDurSec + _kCorrectHoldAfterMoveSec;
      if (_celebrateT! >= doneAt) {
        _celebrateCompleted = true;
        // 완료 후에도 마지막 포개진 상태를 유지해 원래 형태로 되돌아가지 않게 한다.
        _celebrateT = _kCorrectStartSec + _kCorrectMoveDurSec;
        telemetry.completeScene(result: 'success');
        onSceneCompleted?.call();
      }
      return;
    }

    if (_locked && _celebrateT == null) return;

    if (_inIdleHint) {
      _hintElapsed += dt;
      if (_hintElapsed >= _kIdleHintDur) {
        _idleAngle = 0;
        _inIdleHint = false;
        _hintElapsed = 0;
        _idleSec = 0;
      } else {
        // 0 -> 시계(+) -> 0
        final u = (_hintElapsed / _kIdleHintDur).clamp(0.0, 1.0);
        if (u < 0.5) {
          _idleAngle = _kIdleMaxRad * _easeInOutSmooth(u / 0.5);
        } else {
          _idleAngle = _kIdleMaxRad * (1.0 - _easeInOutSmooth((u - 0.5) / 0.5));
        }
      }
      return;
    }

    _idleSec += dt;
    if (_idleSec >= _kIdlePause) {
      _idleSec = 0;
      _inIdleHint = true;
      _hintElapsed = 0;
    }
  }

  double _wrongWobbleAngle() {
    if (!_wrongBusy || _shakeIndex == null) return 0;
    final u = (_shakeT / _kWrongWobbleDur).clamp(0.0, 1.0);
    // 0 -> 시계(+) -> 0 -> 반시계(-) -> 0
    if (u < 0.25) {
      return _kWrongWobbleMaxRad * _easeInOutSmooth(u / 0.25);
    }
    if (u < 0.5) {
      return _kWrongWobbleMaxRad * (1.0 - _easeInOutSmooth((u - 0.25) / 0.25));
    }
    if (u < 0.75) {
      return -_kWrongWobbleMaxRad * _easeInOutSmooth((u - 0.5) / 0.25);
    }
    return -_kWrongWobbleMaxRad * (1.0 - _easeInOutSmooth((u - 0.75) / 0.25));
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    canvas.drawRect(Rect.fromLTWH(0, 0, _gameSize.x, _gameSize.y), _backgroundPaint);

    final tCelebr = _celebrateT;
    final wrongAngle = _wrongWobbleAngle();

    if (tCelebr == null || tCelebr < _kCorrectStartSec) {
      _drawImageCentered(
        canvas,
        _imgCircle,
        _circleCenterWorld,
        _lwCircle * _scale,
        _lhCircle * _scale,
        _idleAngle,
        Vector2.zero(),
      );
    }

    for (var i = 0; i < 3; i++) {
      if (tCelebr != null && tCelebr >= _kCorrectStartSec && i == _correctIndex) {
        continue;
      }
      final c = _choiceCenters[i];
      var alpha = 1.0;
      if (tCelebr != null && i != _correctIndex) {
        alpha = (1.0 - (tCelebr / _kCorrectStartSec)).clamp(0.0, 1.0);
        if (alpha <= 0.02) continue;
      }
      final drawAngle = _idleAngle + ((_shakeIndex == i) ? wrongAngle : 0);
      _drawImageCentered(
        canvas,
        _choiceImageAt(i),
        c,
        _choiceWidthsLogical[i] * _scale,
        _choiceHeightsLogical[i] * _scale,
        drawAngle,
        Vector2.zero(),
        alpha: alpha,
      );
    }

    if (tCelebr != null) {
      _renderCelebration(canvas, tCelebr);
    }
  }

  void _drawImageCentered(
    Canvas canvas,
    ui.Image? img,
    Vector2 center,
    double w,
    double h,
    double angleRad,
    Vector2 extra, {
    double alpha = 1.0,
  }) {
    final o = Offset(center.x + extra.x, center.y + extra.y);
    if (img == null) {
      _fallbackPaint.color = const Color(0xFF90CAF9).withValues(alpha: alpha);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: w, height: h), const Radius.circular(8)),
        _fallbackPaint,
      );
      return;
    }

    final src = Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
    final dst = Rect.fromCenter(center: o, width: w, height: h);
    final shouldRotate = angleRad.abs() > 0.00001;
    if (shouldRotate) {
      canvas.save();
      canvas.translate(o.dx, o.dy);
      canvas.rotate(angleRad);
      canvas.translate(-o.dx, -o.dy);
    }
    if (alpha < 0.999) {
      _imagePaint.colorFilter = ColorFilter.mode(Color.fromRGBO(255, 255, 255, alpha), BlendMode.modulate);
    } else {
      _imagePaint.colorFilter = null;
    }
    canvas.drawImageRect(img, src, dst, _imagePaint);
    if (shouldRotate) {
      canvas.restore();
    }
  }

  void _renderCelebration(Canvas canvas, double t) {
    final bigStart = _choiceCenters[_correctIndex];
    final circleStart = _circleCenterWorld;
    final stack = _toWorld(0, 36);

    if (t >= _kCorrectStartSec) {
      final u = ((t - _kCorrectStartSec) / _kCorrectMoveDurSec).clamp(0.0, 1.0);
      final e = Curves.easeInOutCubic.transform(u);
      final bx = bigStart.x + (stack.x - bigStart.x) * e;
      final by = bigStart.y + (stack.y - bigStart.y) * e;
      final movingBigCenter = Vector2(bx, by);
      final movingBigW = _choiceWidthsLogical[_correctIndex] * _scale;
      final movingBigH = _choiceHeightsLogical[_correctIndex] * _scale;
      _drawImageCentered(canvas, _imgBig, movingBigCenter, movingBigW, movingBigH, 0, Vector2.zero());

      // 노란 원도 같은 타이밍으로 이동하며, 최종 폭은 원기둥 폭과 정확히 맞춘다.
      final targetW = movingBigW * 0.99;
      final targetH = movingBigH * 0.29;
      final lidEndY = movingBigCenter.y - movingBigH * 0.5 + targetH * 0.48;
      final lidX = circleStart.x + (movingBigCenter.x - circleStart.x) * e;
      final lidY = circleStart.y + (lidEndY - circleStart.y) * e;
      final w = (_lwCircle * _scale) + (targetW - (_lwCircle * _scale)) * e;
      final h = (_lhCircle * _scale) + (targetH - (_lhCircle * _scale)) * e;
      final center = Offset(lidX, lidY);
      final dst = Rect.fromCenter(center: center, width: w, height: h);
      if (_imgCircle != null) {
        final img = _imgCircle!;
        final src = Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
        _imagePaint.colorFilter = null;
        canvas.drawImageRect(img, src, dst, _imagePaint);
      } else {
        canvas.drawCircle(center, w * 0.45, Paint()..color = const Color(0xFFFFEB3B));
      }
    }
  }
}

class _Q03TouchLayer extends PositionComponent with TapCallbacks {
  _Q03TouchLayer({required this.host, required Vector2 size})
    : super(position: Vector2.zero(), size: size, priority: 100000);

  final S01Q03Scene host;

  @override
  void onTapDown(TapDownEvent event) {
    host.handleTap(event.localPosition);
    super.onTapDown(event);
  }

  @override
  bool containsLocalPoint(Vector2 point) {
    return point.x >= 0 && point.y >= 0 && point.x <= size.x && point.y <= size.y;
  }
}
