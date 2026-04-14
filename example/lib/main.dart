import 'package:flutter/material.dart';
import 'package:flutter_package_montessori2/flutter_package_montessori2_host.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  if (!Get.isRegistered<SfxService>()) {
    Get.put(SfxService(), permanent: true);
  }
  if (!Get.isRegistered<TtsService>()) {
    Get.put(TtsService(), permanent: true);
  }
  if (!Get.isRegistered<MontessoriSessionController>()) {
    Get.put(MontessoriSessionController(), permanent: true);
  }

  runApp(const MontessoriExampleApp());
}

class MontessoriExampleApp extends StatelessWidget {
  const MontessoriExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(1220, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: 'Montessori Example',
          debugShowCheckedModeBanner: false,
          home: child,
        );
      },
      child: const SessionSelectPage(),
    );
  }
}
