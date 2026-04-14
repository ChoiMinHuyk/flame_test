import 'package:flutter_package_montessori2/src/constants/montessori_asset_paths.dart';

/// 패키지 **공용** 효과음 ID → 에셋 경로 (`just_audio` / `rootBundle`용 전체 키).
///
/// 여기에는 앱 전역에서 자주 쓰는 소수(예: 완료음)만 둔다.
/// **문항 전용 SFX는 넣지 말 것** — 문항 JSON의 `payload.sfxById`와
/// [SfxService.setQuestionBindings]로 문항 진입 시 등록한다.
abstract final class MontessoriPackageSfxCatalog {
  static final Map<String, String> commonById =
      Map<String, String>.unmodifiable({
    'complete': MontessoriAssetPaths.packageAsset('assets/sfx/complete.m4a'),
    'sessionFinish':
        MontessoriAssetPaths.packageAsset('assets/sfx/session_finish.m4a'),
  });
}
