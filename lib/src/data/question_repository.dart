import 'package:flutter_package_montessori2/src/models/session_plan.dart';

/// 세션 JSON 로드 추상(호스트에서 구현해 주입 가능).
abstract class QuestionRepository {
  Future<SessionPlan> loadSession();
}
