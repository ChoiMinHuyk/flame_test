import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_package_montessori2/src/constants/montessori_asset_paths.dart';
import 'package:flutter_package_montessori2/src/data/question_repository.dart';
import 'package:flutter_package_montessori2/src/models/session_plan.dart';

/// 패키지 번들에 포함된 JSON을 로드하는 기본 저장소.
class PackageQuestionRepository implements QuestionRepository {
  PackageQuestionRepository({this.assetPath});

  /// null이면 샘플 세션 경로 사용.
  final String? assetPath;

  @override
  Future<SessionPlan> loadSession() async {
    final path = assetPath ?? MontessoriAssetPaths.jsonSession01();
    try {
      final raw = await rootBundle.loadString(path);
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return SessionPlan.fromJson(map);
    } catch (e, st) {
      debugPrint('PackageQuestionRepository.loadSession 실패: $e\n$st');
      rethrow;
    }
  }
}
