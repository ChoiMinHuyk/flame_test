import 'dart:async';

import 'package:flutter_package_montessori2/src/constants/montessori_asset_paths.dart';
import 'package:flutter_package_montessori2/src/custom/custom_print.dart';
import 'package:flutter_package_montessori2/src/controllers/montessori_session_controller.dart';
import 'package:flutter_package_montessori2/src/models/telemetry_snapshot.dart';
import 'package:flutter_package_montessori2/src/pages/result_page.dart';
import 'package:flutter_package_montessori2/src/service/sfx_service.dart';
import 'package:flutter_package_montessori2/src/telemetry/telemetry_recorder.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

/// 게임 위젯 생명주기·SFX 연결·재시작 키·문항/세션 완료 시퀀스.
class GameHostController extends GetxController {
  GameHostController({MontessoriSessionController? session})
      : _session = session ?? Get.find<MontessoriSessionController>();

  final MontessoriSessionController _session;

  final RxInt gameKey = 0.obs;
  final Rxn<TelemetryRecorder> telemetry = Rxn<TelemetryRecorder>();

  /// `null`이면 오버레이 없음. 값이 있으면 [GameHostPage]에서 Lottie 1회 재생.
  final Rxn<String> activeOverlayLottieAsset = Rxn<String>();

  final List<TelemetrySnapshot> _completedQuestionSnapshots = [];

  Worker? _sessionIndexWorker;
  bool _completionSequenceRunning = false;

  /// [restartCurrentQuestion]마다 증가. 진행 중 완료 시퀀스는 세대가 바뀌면 중단한다.
  int _completionGeneration = 0;

  @override
  void onInit() {
    super.onInit();
    cprint(
      '[GameHostController] onInit: SfxService 등록 여부=${Get.isRegistered<SfxService>()}',
    );
    _completedQuestionSnapshots.clear();
    startQuestionTelemetry();
    _sessionIndexWorker = ever<int>(_session.currentIndex, (_) {
      syncSfxBindingsForCurrentQuestion();
    });
    syncSfxBindingsForCurrentQuestion();
    _prefetchCompletionLotties();
  }

  /// 문항/세션 완료 Lottie를 미리 디코딩해 두어, 완료 시점 체감 지연을 줄인다.
  void _prefetchCompletionLotties() {
    unawaited(_prefetchCompletionLottiesAsync());
  }

  Future<void> _prefetchCompletionLottiesAsync() async {
    final pkg = MontessoriAssetPaths.packageName;
    try {
      await AssetLottie(
        MontessoriAssetPaths.lottieCompleteQuestionAsset,
        package: pkg,
        backgroundLoading: true,
      ).load();
      await AssetLottie(
        MontessoriAssetPaths.lottieCompleteSessionAsset,
        package: pkg,
        backgroundLoading: true,
      ).load();
    } catch (_) {
      // 에셋 누락·포맷 오류는 무시; 실제 재생 시 위젯에서 다시 시도한다.
    }
  }

  @override
  void onClose() {
    _sessionIndexWorker?.dispose();
    super.onClose();
  }

  /// 현재 문항의 `sfxById`만 [SfxService]에 반영한다.
  void syncSfxBindingsForCurrentQuestion() {
    if (!Get.isRegistered<SfxService>()) {
      cprint(
        '[GameHostController] syncSfxBindingsForCurrentQuestion: SfxService 미등록 — '
        'SFX 재생·바인딩 모두 스킵. main() 등에서 Get.put(SfxService(), permanent: true) 필요',
      );
      return;
    }
    final q = _session.currentQuestion;
    cprint(
      '[GameHostController] syncSfxBindings: questionId=${q?.id}, '
      '바인딩 ${q?.sfxBindings.length ?? 0}개',
    );
    Get.find<SfxService>().setQuestionBindings(q?.sfxBindings ?? const {});
  }

  void startQuestionTelemetry() {
    telemetry.value = TelemetryRecorder();
  }

  void restartCurrentQuestion() {
    _completionGeneration++;
    _releaseCompletionLockAndOverlay();
    startQuestionTelemetry();
    gameKey.value++;
    syncSfxBindingsForCurrentQuestion();
  }

  void _releaseCompletionLockAndOverlay() {
    _completionSequenceRunning = false;
    activeOverlayLottieAsset.value = null;
    final c = _lottiePhase;
    _lottiePhase = null;
    if (c != null && !c.isCompleted) {
      c.complete();
    }
  }

  void onRequestSfx(String id) {
    if (Get.isRegistered<SfxService>()) {
      cprint('[GameHostController] onRequestSfx: id=$id → SfxService.play 호출');
      unawaited(Get.find<SfxService>().play(id));
    } else {
      cprint('[GameHostController] onRequestSfx: id=$id 스킵 — SfxService 미등록');
    }
  }

  /// Lottie 1회 재생이 끝나면 호출한다.
  void onOverlayLottieFinished() {
    activeOverlayLottieAsset.value = null;
    final c = _lottiePhase;
    _lottiePhase = null;
    if (c != null && !c.isCompleted) {
      c.complete();
    }
    Future.microtask(() async {
      if (!Get.isRegistered<SfxService>()) return;
      try {
        await Get.find<SfxService>().resumeBgm();
      } catch (e) {
        cprint('[GameHostController] BGM resume 실패: $e');
      }
    });
  }

  Completer<void>? _lottiePhase;

  Future<void> _waitLottiePhase(String assetName, {bool pauseBgm = true}) async {
    if (pauseBgm && Get.isRegistered<SfxService>()) {
      try {
        await Get.find<SfxService>().pauseBgm();
      } catch (e) {
        cprint('[GameHostController] BGM pause 실패: $e');
      }
    }
    final c = Completer<void>();
    _lottiePhase = c;
    activeOverlayLottieAsset.value = assetName;
    await c.future;
  }

  void onSceneCompleted() {
    unawaited(_runCompletionSequence());
  }

  Future<void> _runCompletionSequence() async {
    if (_completionSequenceRunning) return;
    _completionSequenceRunning = true;
    final gen = _completionGeneration;
    try {
      final SfxService? sfx =
          Get.isRegistered<SfxService>() ? Get.find<SfxService>() : null;
      if (sfx == null) {
        cprint(
          '[GameHostController] _runCompletionSequence: SfxService 미등록 — '
          'complete/sessionFinish SFX 스킵',
        );
      }

      if (_session.hasNext) {
        // 다음 문항이 있으면 BGM 먼저 정지 후, 완료 SFX + 문항 완료 Lottie를 동시에 시작.
        cprint('[GameHostController] 완료 시퀀스: complete SFX + 문항 완료 Lottie 동시 시작');
        if (sfx != null) {
          try {
            await sfx.pauseBgm();
          } catch (e) {
            cprint('[GameHostController] 완료 시퀀스(BGM pause) 실패: $e');
          }
        }
        if (sfx != null) {
          unawaited(sfx.play('complete'));
        }
        await _waitLottiePhase(
          MontessoriAssetPaths.lottieCompleteQuestionAsset,
          pauseBgm: false,
        );
        if (gen != _completionGeneration) return;
        final recorder = telemetry.value;
        if (recorder != null) {
          recorder.finalizeAt(DateTime.now());
          final snap = recorder.snapshot();
          if (snap.isNotEmpty) {
            _completedQuestionSnapshots.add(Map<String, Object?>.from(snap));
          }
        }
        _session.nextQuestion();
        restartCurrentQuestion();
        return;
      }

      // 세션 마지막 문항도 BGM 먼저 정지 후, 종료 SFX + 세션 완료 Lottie 동시 시작.
      cprint('[GameHostController] 완료 시퀀스: sessionFinish SFX + 세션 완료 Lottie 동시 시작');
      if (sfx != null) {
        try {
          await sfx.pauseBgm();
        } catch (e) {
          cprint('[GameHostController] 세션 종료(BGM pause) 실패: $e');
        }
      }
      if (sfx != null) {
        unawaited(sfx.play('sessionFinish'));
      }
      await _waitLottiePhase(
        MontessoriAssetPaths.lottieCompleteSessionAsset,
        pauseBgm: false,
      );
      if (gen != _completionGeneration) return;
      final recorder = telemetry.value;
      if (recorder != null) {
        recorder.finalizeAt(DateTime.now());
        final snap = recorder.snapshot();
        if (snap.isNotEmpty) {
          _completedQuestionSnapshots.add(Map<String, Object?>.from(snap));
        }
      }

      final copies = List<TelemetrySnapshot>.from(_completedQuestionSnapshots);
      await Get.off(() => ResultPage(sessionSnapshots: copies));
    } finally {
      _completionSequenceRunning = false;
    }
  }
}
