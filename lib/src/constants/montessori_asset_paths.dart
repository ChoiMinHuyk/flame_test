/// 패키지 에셋 경로 상수 (`rootBundle` / `setAsset`용).
abstract final class MontessoriAssetPaths {
  static const String packageName = 'flutter_package_montessori2';

  /// `rootBundle.loadString` 등에 사용.
  static String packageAsset(String relativeFromPackageRoot) =>
      'packages/$packageName/$relativeFromPackageRoot';

  /// 기본 샘플 차시 JSON (1차시).
  static String jsonSession01() =>
      packageAsset('assets/json/session_01.json');

  /// 문항 완료 Lottie (에셋 이름만, [AssetLottie] + [packageName]과 함께 사용).
  static const String lottieCompleteQuestionAsset =
      'assets/json/complete_question.json';

  /// 세션 완료 Lottie.
  static const String lottieCompleteSessionAsset =
      'assets/json/complete_session.json';
}
