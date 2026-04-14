/// 문항 상단 앱바·지시용 헤더(제목·지시 오디오 등 문항별).
///
/// 되돌리기/닫기/닫기 확인 문구는 [MontessoriQuestionShellConstants]에서 공통 처리.
/// 씬용 이미지는 `payload.images`를 사용한다.
class QuestionHeader {
  const QuestionHeader({
    required this.title,
    this.instructionAudioPath,
    this.progressNumeratorOverride,
    this.progressDenominatorOverride,
  });

  final String title;
  final String? instructionAudioPath;
  final int? progressNumeratorOverride;
  final int? progressDenominatorOverride;

  factory QuestionHeader.fromJson(Map<String, dynamic> json) {
    return QuestionHeader(
      title: json['title'] as String? ?? '',
      instructionAudioPath: json['instructionAudioPath'] as String?,
      progressNumeratorOverride: json['progressNumeratorOverride'] as int?,
      progressDenominatorOverride: json['progressDenominatorOverride'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        if (instructionAudioPath != null)
          'instructionAudioPath': instructionAudioPath,
        if (progressNumeratorOverride != null)
          'progressNumeratorOverride': progressNumeratorOverride,
        if (progressDenominatorOverride != null)
          'progressDenominatorOverride': progressDenominatorOverride,
      };
}
