import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_package_montessori2/flutter_package_montessori2_host.dart';
import 'package:get/get.dart';
import 'package:montessori_core_example/main.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.put(SfxService(), permanent: true);
    Get.put(TtsService(), permanent: true);
    Get.put(MontessoriSessionController(), permanent: true);
  });

  tearDown(Get.reset);

  testWidgets('루트 위젯이 빌드된다', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1220, 690));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MontessoriExampleApp());
    await tester.pump();

    expect(find.textContaining('몬테소리'), findsOneWidget);
  });
}
