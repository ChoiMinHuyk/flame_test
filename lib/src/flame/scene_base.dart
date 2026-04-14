import 'package:flame/components.dart';
import 'package:flutter_package_montessori2/src/models/question.dart';
import 'package:flutter_package_montessori2/src/telemetry/telemetry_recorder.dart';

/// 씬 공통(텔레메트리·SFX 콜백·완료 콜백).
abstract class SceneBase extends Component {
  SceneBase({
    required this.question,
    required this.telemetry,
    this.onRequestSfx,
    this.onSceneCompleted,
  });

  final Question question;
  final TelemetryRecorder telemetry;
  final void Function(String sfxId)? onRequestSfx;
  final void Function()? onSceneCompleted;
}
