import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';

/// TTS(싱글톤 `GetxService`). 효과음과 역할 분리.
class TtsService extends GetxService {
  final FlutterTts _tts = FlutterTts();

  @override
  void onInit() {
    super.onInit();
    unawaited(_initLanguage());
  }

  Future<void> _initLanguage() async {
    try {
      await _tts.setLanguage('ko-KR');
    } catch (_) {}
  }

  Future<void> speak(String text) async {
    if (text.isEmpty) return;
    try {
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
