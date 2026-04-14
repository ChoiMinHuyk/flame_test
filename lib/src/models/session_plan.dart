import 'package:flutter_package_montessori2/src/models/question.dart';

/// 차시(세션) 계획.
class SessionPlan {
  const SessionPlan({
    required this.sessionId,
    required this.title,
    required this.questions,
  });

  final String sessionId;
  final String title;
  final List<Question> questions;

  factory SessionPlan.fromJson(Map<String, dynamic> json) {
    final q = json['questions'] as List<dynamic>? ?? const [];
    return SessionPlan(
      sessionId: json['sessionId'] as String? ?? 'session',
      title: json['title'] as String? ?? '',
      questions: q
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'sessionId': sessionId,
        'title': title,
        'questions': questions.map((e) => e.toJson()).toList(),
      };
}
