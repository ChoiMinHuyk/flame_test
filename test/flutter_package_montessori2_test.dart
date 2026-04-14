import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_package_montessori2/flutter_package_montessori2.dart';

void main() {
  test('TelemetryRecorder beginScene 후 스냅샷에 questionId 포함', () {
    final t = TelemetryRecorder();
    t.beginScene(questionId: 'q1', sceneKind: 'dragDropItemToSlots');
    expect(t.snapshot()['questionId'], 'q1');
  });
}
