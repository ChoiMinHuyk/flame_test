import 'package:get/get.dart';
import 'package:flutter_package_montessori2/src/data/package_question_repository.dart';
import 'package:flutter_package_montessori2/src/data/question_repository.dart';
import 'package:flutter_package_montessori2/src/models/question.dart';
import 'package:flutter_package_montessori2/src/models/session_plan.dart';

/// 차시·문항 인덱스·로드.
class MontessoriSessionController extends GetxController {
  MontessoriSessionController({QuestionRepository? repository})
      : _repository = repository ?? PackageQuestionRepository();

  final QuestionRepository _repository;

  final Rxn<SessionPlan> session = Rxn<SessionPlan>();
  final RxInt currentIndex = 0.obs;
  final RxBool loading = false.obs;
  final Rxn<String> loadError = Rxn<String>();

  Question? get currentQuestion {
    final s = session.value;
    if (s == null || s.questions.isEmpty) return null;
    final i = currentIndex.value.clamp(0, s.questions.length - 1);
    return s.questions[i];
  }

  int get questionCount => session.value?.questions.length ?? 0;

  Future<void> loadSession({String? packageAssetPath}) async {
    loading.value = true;
    loadError.value = null;
    try {
      final repo = packageAssetPath != null
          ? PackageQuestionRepository(assetPath: packageAssetPath)
          : _repository;
      final plan = await repo.loadSession();
      session.value = plan;
      currentIndex.value = 0;
    } catch (e) {
      loadError.value = e.toString();
    } finally {
      loading.value = false;
    }
  }

  void goToQuestion(int index) {
    final s = session.value;
    if (s == null || s.questions.isEmpty) return;
    currentIndex.value = index.clamp(0, s.questions.length - 1);
  }

  void nextQuestion() => goToQuestion(currentIndex.value + 1);

  bool get hasNext {
    final s = session.value;
    if (s == null) return false;
    return currentIndex.value < s.questions.length - 1;
  }
}
