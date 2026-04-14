import 'package:flutter/material.dart';
import 'package:flutter_package_montessori2/src/common/theme/colors.dart';
import 'package:flutter_package_montessori2/src/custom/custom_gesture.dart';
import 'package:flutter_package_montessori2/src/util/utils.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

/// Scaffold의 appBar로 쓸 수 있는 커스텀 앱바.
/// 현재/전체 문항 수 + LinearProgressIndicator, 오른쪽 상단 닫기 버튼(탭 시 알럿).
class CustomProgressAppBar extends StatelessWidget implements PreferredSizeWidget {
  CustomProgressAppBar({
    super.key,
    required this.currentQuestionIndex,
    required this.totalQuestionCount,
    required this.onClose,
    this.onPause,
    this.onResume,
  });

  /// 현재 문항 번호 (1-based 표시용).
  final int currentQuestionIndex;

  /// 전체 문항 수.
  final int totalQuestionCount;

  /// 닫기 버튼 탭 시 호출. 알럿 확인 후 확인 시에만 호출해도 됨.
  final VoidCallback onClose;

  /// 종료 다이얼로그 표시 시 게임 일시정지/재개.
  final VoidCallback? onPause;
  final VoidCallback? onResume;
  final double preferredHeight = 65.h;

  @override
  Size get preferredSize => Size.fromHeight(preferredHeight);

  @override
  Widget build(BuildContext context) {
    final progress = totalQuestionCount > 0
        ? (currentQuestionIndex.clamp(0, totalQuestionCount) / totalQuestionCount)
        : 0.0;
    return Container(
      height: preferredHeight,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 6),
      decoration: BoxDecoration(color: AppColors.scaffoldBg),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,

            child: CGestureDetector(
              onTap: () {
                onPause?.call();
                Util.showDialog(
                  message: '평가 진행 중 종료할 경우\n기록이 저장되지 않습니다.',
                  buttonNum: 2,
                  messageFontSize: 22.sp,
                  confirmButtonTitle: '종료하기',
                  negativeButtonTitle: '취소',
                  onConfirmClick: () => Get.back(),
                  onNegativeClick: () {
                    onResume?.call();
                  },
                );
              },
              child: Icon(Icons.close, color: Color(0XFFB3B9C0), size: 30.r),
            ),
          ),
          SizedBox(height: 5.h),
          LinearProgressIndicator(
            value: progress,
            minHeight: 5.h,
            borderRadius: BorderRadius.circular(5.r),
            backgroundColor: Color(0XFFDAEBFF),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0XFF0077FF)),
          ),
        ],
      ),
    );
  }
}
