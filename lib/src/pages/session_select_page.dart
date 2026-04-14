import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_package_montessori2/src/constants/montessori_session_catalog.dart';
import 'package:flutter_package_montessori2/src/controllers/montessori_session_controller.dart';
import 'package:flutter_package_montessori2/src/custom/custom_text.dart';
import 'package:flutter_package_montessori2/src/pages/game_host_page.dart';
import 'package:flutter_package_montessori2/src/service/sfx_service.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

/// 세션(차시) 진입 전 선택·로드 화면. 차시는 GridView에서 바로 선택한다.
class SessionSelectPage extends StatefulWidget {
  const SessionSelectPage({super.key});

  @override
  State<SessionSelectPage> createState() => _SessionSelectPageState();
}

class _SessionSelectPageState extends State<SessionSelectPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<SfxService>()) {
        unawaited(Get.find<SfxService>().playBgm());
      }
    });
  }

  @override
  void dispose() {
    if (Get.isRegistered<SfxService>()) {
      unawaited(Get.find<SfxService>().stopBgm());
    }
    super.dispose();
  }

  Future<void> _openSession(
    BuildContext context,
    MontessoriSessionController sessionCtrl,
    MontessoriSessionCatalogEntry entry,
  ) async {
    await sessionCtrl.loadSession(packageAssetPath: entry.packageAssetPath);
    if (!context.mounted) return;
    if (sessionCtrl.loadError.value != null) {
      Get.snackbar('차시 로드 실패', sessionCtrl.loadError.value!, snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (sessionCtrl.session.value == null) return;
    Get.to(() => const GameHostPage());
  }

  @override
  Widget build(BuildContext context) {
    final sessionCtrl = Get.find<MontessoriSessionController>();
    final entries = MontessoriSessionCatalog.entries;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CText(text: '몬테소리 Flame', fontSize: 28.sp, fontWeight: FontWeight.bold),

                  SizedBox(height: 8.h),
                  CText(text: '차시를 선택하세요', fontSize: 16.sp, fontColor: Theme.of(context).colorScheme.onSurfaceVariant),
                  SizedBox(height: 16.h),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 16.h,
                        crossAxisSpacing: 16.w,
                        childAspectRatio: 1.15,
                      ),
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => _openSession(context, sessionCtrl, entry),
                            child: Padding(
                              padding: EdgeInsets.all(16.w),
                              child: Center(
                                child: CText(
                                  text: entry.gridTitle,
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w600,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Obx(() {
              if (!sessionCtrl.loading.value) {
                return const SizedBox.shrink();
              }
              return ColoredBox(
                color: Colors.black26,
                child: Center(
                  child: SizedBox(width: 48.w, height: 48.w, child: const CircularProgressIndicator()),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
