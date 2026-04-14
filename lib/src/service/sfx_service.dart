import 'dart:async';

import 'package:flutter_package_montessori2/src/constants/montessori_asset_paths.dart';
import 'package:flutter_package_montessori2/src/constants/montessori_package_sfx_catalog.dart';
import 'package:flutter_package_montessori2/src/custom/custom_print.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';

/// 효과음·BGM 재생(싱글톤 `GetxService`).
///
/// - **공용 SFX**: [MontessoriPackageSfxCatalog.commonById] + [hostCommonOverrides]
/// - **문항 전용**: [setQuestionBindings]
/// - **BGM**: [playBgm] / [stopBgm] / [pauseBgm] / [resumeBgm] — 전용 [AudioPlayer] 1개, 루프
///
/// [play]는 문항 바인딩을 먼저 보고, 없으면 공용 맵을 본다.
/// `complete` / `sessionFinish`는 호출마다 새 [AudioPlayer]로 재생 후 dispose.
class SfxService extends GetxService {
  SfxService({Map<String, String> hostCommonOverrides = const {}})
    : _common = {...MontessoriPackageSfxCatalog.commonById, ...hostCommonOverrides};

  final Map<String, String> _common;
  Map<String, String> _questionBindings = const {};
  final AudioPlayer _player = AudioPlayer();

  AudioPlayer? _bgmPlayer;
  bool _bgmPausedByOverlay = false;

  static String get _bgmAssetPath => MontessoriAssetPaths.packageAsset('assets/sfx/bgm.mp3');

  @override
  void onInit() {
    super.onInit();
    cprint(
      '[SfxService] onInit: 공용 SFX 키 ${_common.length}개 (${_common.keys.join(", ")}), '
      '문항용 공유 AudioPlayer 1개 + BGM 전용 플레이어(미생성)',
    );
  }

  /// 이전 문항 바인딩을 지우고, 현재 문항에서 쓸 ID→경로만 둔다.
  void setQuestionBindings(Map<String, String> idToPath) {
    _questionBindings = Map<String, String>.from(idToPath);
    cprint(
      '[SfxService] setQuestionBindings: ${idToPath.length}개 '
      '${idToPath.isEmpty ? "(비어 있음)" : idToPath.entries.map((e) => "${e.key}→${e.value}").join(", ")}',
    );
  }

  /// 완료/세션 종료음: 매 호출 새 플레이어 (공용 ID 전용).
  ///
  /// `play()` Future는 재생 **시작** 시점에서 끝날 수 있어, 곧바로 `dispose`하면
  /// 출력이 잘린다. [ProcessingState.completed]까지 기다린 뒤 해제한다.
  Future<void> _playEphemeralPath(String path, String logLabel) async {
    final player = AudioPlayer();
    try {
      cprint('[SfxService] ephemeral($logLabel): setAsset + play');
      await setJustAudioAssetFromPath(player, path);
      await player.play();
      cprint('[SfxService] ephemeral($logLabel): play() 반환, 재생 끝까지 대기');
      await _awaitEphemeralPlaybackEnd(player, logLabel);
      cprint('[SfxService] ephemeral($logLabel): 재생 종료 대기 완료');
    } catch (e, st) {
      cprint('[SfxService] ephemeral($logLabel) 실패: $e');
      cprint('[SfxService] stack: $st');
    } finally {
      await player.dispose();
      cprint('[SfxService] ephemeral($logLabel): dispose 완료');
    }
  }

  Future<void> _awaitEphemeralPlaybackEnd(AudioPlayer player, String logLabel) async {
    var maxWait = const Duration(seconds: 30);
    try {
      final d = player.duration;
      if (d != null && d > Duration.zero) {
        final capped = d + const Duration(seconds: 2);
        if (capped < maxWait) {
          maxWait = capped;
        }
      }
    } catch (_) {}
    try {
      await player.processingStateStream.firstWhere((s) => s == ProcessingState.completed).timeout(maxWait);
    } on TimeoutException {
      cprint('[SfxService] ephemeral($logLabel): completed 대기 타임아웃 ($maxWait)');
    } catch (e) {
      cprint('[SfxService] ephemeral($logLabel): 완료 대기 중 오류: $e');
    }
  }

  Future<void> play(String id) async {
    cprint('[SfxService] play 요청: id=$id');
    final path = _questionBindings[id] ?? _common[id];
    if (path == null || path.isEmpty) {
      cprint(
        '[SfxService] play 스킵: id=$id 에 대한 경로 없음 '
        '(문항 바인딩 키: ${_questionBindings.keys.toList()}, 공용 키: ${_common.keys.toList()})',
      );
      return;
    }
    final source = _questionBindings.containsKey(id) ? '문항바인딩' : '공용카탈로그';
    cprint('[SfxService] play 경로 해석: id=$id, 출처=$source, path=$path');

    if (id == 'complete' || id == 'sessionFinish') {
      await _playEphemeralPath(path, id);
      return;
    }

    try {
      await _player.stop();
      cprint('[SfxService] play: stop() 완료 (공유 플레이어)');
      await setJustAudioAssetFromPath(_player, path);
      cprint('[SfxService] setAsset 완료, play() 호출');
      await _player.play();
      cprint('[SfxService] play() 완료: id=$id');
    } catch (e, st) {
      cprint('[SfxService] play($id) 실패: $e');
      cprint('[SfxService] stack: $st');
    }
  }

  /// 패키지 `assets/sfx/bgm.mp3` 무한 루프 재생.
  Future<void> playBgm() async {
    if (_bgmPlayer != null && !_bgmPausedByOverlay) {
      try {
        if (_bgmPlayer!.playing) {
          cprint('[SfxService] BGM 이미 재생 중, playBgm 스킵');
          return;
        }
      } catch (_) {}
    }
    cprint('[SfxService] BGM play 요청');
    await stopBgm();
    final p = AudioPlayer();
    _bgmPlayer = p;
    _bgmPausedByOverlay = false;
    try {
      await setJustAudioAssetFromPath(p, _bgmAssetPath);
      await p.setLoopMode(LoopMode.one);
      await p.play();
      cprint('[SfxService] BGM play 시작됨');
    } catch (e, st) {
      cprint('[SfxService] BGM play 실패: $e');
      cprint('[SfxService] stack: $st');
      await p.dispose();
      _bgmPlayer = null;
    }
  }

  Future<void> stopBgm() async {
    final p = _bgmPlayer;
    _bgmPlayer = null;
    _bgmPausedByOverlay = false;
    if (p != null) {
      cprint('[SfxService] BGM stop / dispose');
      await p.dispose();
    }
  }

  Future<void> pauseBgm() async {
    final p = _bgmPlayer;
    if (p == null) return;
    try {
      await p.pause();
      _bgmPausedByOverlay = true;
      cprint('[SfxService] BGM pause');
    } catch (e) {
      cprint('[SfxService] BGM pause 실패: $e');
    }
  }

  Future<void> resumeBgm() async {
    final p = _bgmPlayer;
    if (p == null || !_bgmPausedByOverlay) return;
    try {
      await p.play();
      _bgmPausedByOverlay = false;
      cprint('[SfxService] BGM resume');
    } catch (e) {
      cprint('[SfxService] BGM resume 실패: $e');
    }
  }

  @override
  void onClose() {
    final bgm = _bgmPlayer;
    _bgmPlayer = null;
    if (bgm != null) {
      unawaited(bgm.dispose());
    }
    cprint('[SfxService] onClose: 공유 SFX AudioPlayer dispose');
    unawaited(_player.dispose());
    super.onClose();
  }
}

Future<void> setJustAudioAssetFromPath(AudioPlayer player, String path) async {
  if (path.startsWith('packages/')) {
    final withoutPrefix = path.substring('packages/'.length);
    final i = withoutPrefix.indexOf('/');
    if (i <= 0) {
      await player.setAsset(path);
    } else {
      final pkg = withoutPrefix.substring(0, i);
      final rel = withoutPrefix.substring(i + 1);
      await player.setAsset(rel, package: pkg);
    }
  } else {
    await player.setAsset(path);
  }
}
