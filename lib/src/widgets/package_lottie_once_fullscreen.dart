import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// [LottieComposition.duration]이 0에 가까울 때(메타 깨짐 등) 프레임·fps로 복구한다.
Duration _effectiveLottieDuration(LottieComposition c) {
  final d = c.duration;
  if (d.inMilliseconds > 0) return d;
  final fr = c.frameRate;
  final frames = c.durationFrames;
  if (fr > 0 && frames > 0) {
    final ms = ((frames / fr) * 1000).round().clamp(800, 120000);
    return Duration(milliseconds: ms);
  }
  return const Duration(seconds: 3);
}

/// 패키지 에셋 Lottie를 1회 재생한 뒤 [onCompleted]를 호출한다. 로드 실패 시에도 완료 콜백을 부른다.
///
/// 배경은 투명, 로드 중에는 인디케이터만 표시한다. 캐시 히트 시 로드가 빠르면 곧바로 Lottie가 그려진다.
class PackageLottieOnceFullscreen extends StatefulWidget {
  const PackageLottieOnceFullscreen({
    required this.assetName,
    required this.package,
    required this.onCompleted,
    super.key,
  });

  final String assetName;
  final String package;
  final VoidCallback onCompleted;

  @override
  State<PackageLottieOnceFullscreen> createState() =>
      _PackageLottieOnceFullscreenState();
}

class _PackageLottieOnceFullscreenState extends State<PackageLottieOnceFullscreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  LottieComposition? _composition;

  /// [didUpdateWidget]으로 중복 로드가 겹칠 때 이전 비동기 완료를 무시한다.
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _loadAndPlay();
  }

  @override
  void didUpdateWidget(PackageLottieOnceFullscreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetName != widget.assetName ||
        oldWidget.package != widget.package) {
      _loadGeneration++;
      setState(() => _composition = null);
      _controller.reset();
      _loadAndPlay();
    }
  }

  Future<void> _loadAndPlay() async {
    final gen = _loadGeneration;
    try {
      final composition = await AssetLottie(
        widget.assetName,
        package: widget.package,
        backgroundLoading: true,
      ).load();
      if (!mounted || gen != _loadGeneration) return;
      setState(() => _composition = composition);
      _controller.duration = _effectiveLottieDuration(composition);
      await _controller.forward(from: 0);
      if (!mounted || gen != _loadGeneration) return;
      widget.onCompleted();
    } catch (_) {
      if (mounted && gen == _loadGeneration) widget.onCompleted();
    }
  }

  @override
  void dispose() {
    _loadGeneration++;
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      color: Colors.transparent,
      child: SizedBox.expand(
        child: _composition == null
            ? const Center(
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              )
            : Lottie(
                composition: _composition,
                controller: _controller,
                animate: false,
                fit: BoxFit.contain,
              ),
      ),
    );
  }
}
