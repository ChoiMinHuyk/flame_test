import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_package_montessori2/src/constants/montessori_asset_paths.dart';
import 'package:flutter_package_montessori2/src/constants/montessori_question_shell_constants.dart';
import 'package:flutter_package_montessori2/src/controllers/game_host_controller.dart';
import 'package:flutter_package_montessori2/src/controllers/montessori_session_controller.dart';
import 'package:flutter_package_montessori2/src/custom/custom_appbar.dart';
import 'package:flutter_package_montessori2/src/custom/custom_text.dart';
import 'package:flutter_package_montessori2/src/flame/montessori_flame_game.dart';
import 'package:flutter_package_montessori2/src/service/sfx_service.dart';
import 'package:flutter_package_montessori2/src/util/utils.dart';
import 'package:flutter_package_montessori2/src/widgets/package_lottie_once_fullscreen.dart';
import 'package:get/get.dart';

/// 상단 고정 앱바 + Flame 영역.
class GameHostPage extends StatefulWidget {
  const GameHostPage({super.key});

  @override
  State<GameHostPage> createState() => _GameHostPageState();
}

class _GameHostPageState extends State<GameHostPage> {
  late final GameHostController _host;

  @override
  void initState() {
    super.initState();
    _host = Get.put(GameHostController());
    // 세션 선택이 Get.off 되며 dispose·stopBgm 된 경우 등 BGM 재시작. 이미 재생 중이면 SfxService 가드로 스킵.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<SfxService>()) {
        unawaited(Get.find<SfxService>().playBgm());
      }
    });
  }

  @override
  void dispose() {
    Get.delete<GameHostController>();
    super.dispose();
  }

  void _confirmClose() {
    final title = MontessoriQuestionShellConstants.closeConfirmTitle;
    final msg = MontessoriQuestionShellConstants.closeConfirmMessage;
    Util.showDialog(
      message: '$title\n\n$msg',
      buttonNum: 2,
      confirmButtonTitle: '나가기',
      negativeButtonTitle: '취소',
      onConfirmClick: () => Get.back(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = Get.find<MontessoriSessionController>();

    return Obx(() {
      final q = session.currentQuestion;
      if (q == null) {
        return Scaffold(
          body: SafeArea(
            child: Center(child: CText(text: '문항이 없습니다.')),
          ),
        );
      }

      final header = q.header;
      final displayIndex = session.currentIndex.value + 1;
      final total = session.questionCount;

      /// `Scaffold.appBar` + `body`로 분리해 Flame은 앱바 아래 영역의 레이아웃만 사용한다.
      return Scaffold(
        appBar: CustomQuestionAppBar(
          header: header,
          currentDisplayIndex: displayIndex,
          totalQuestions: total,
          onUndo: _host.restartCurrentQuestion,
          onClosePressed: _confirmClose,
        ),
        body: SafeArea(
          top: false,
          child: ColoredBox(
            color: Colors.white,
            child: Obx(() {
              final tel = _host.telemetry.value;
              if (tel == null) {
                return const SizedBox.shrink();
              }
              return Stack(
                fit: StackFit.expand,
                children: [
                  GameWidget(
                    key: ValueKey(_host.gameKey.value),
                    game: MontessoriFlameGame(
                      question: q,
                      telemetry: tel,
                      onRequestSfx: _host.onRequestSfx,
                      onSceneCompleted: _host.onSceneCompleted,
                    ),
                    loadingBuilder: (context) => const ColoredBox(color: Color(0xFFFFFFFF)),
                  ),

                  Obx(() {
                    final asset = _host.activeOverlayLottieAsset.value;
                    if (asset == null || asset.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Positioned.fill(
                      child: PackageLottieOnceFullscreen(
                        key: ValueKey(asset),
                        assetName: asset,
                        package: MontessoriAssetPaths.packageName,
                        onCompleted: _host.onOverlayLottieFinished,
                      ),
                    );
                  }),
                ],
              );
            }),
          ),
        ),
      );
    });
  }
}
