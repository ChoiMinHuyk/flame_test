import 'package:flutter/material.dart';
import 'package:flutter_package_montessori2/src/custom/custom_dialog.dart';
import 'package:flutter_package_montessori2/src/custom/custom_gesture.dart';
import 'package:flutter_package_montessori2/src/custom/custom_text.dart';
import 'package:flutter_package_montessori2/src/custom/custom_print.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class Util {
  // date - 바꿀놈
  // pattern - 바꿀패턴
  static String formatDate(String? date, String pattern) {
    if (date == null) {
      return '';
    } else {
      try {
        DateTime dateTime = DateTime.parse(date);
        String formatted = DateFormat(pattern).format(dateTime);
        return formatted;
      } catch (e) {
        cprint('e =================== ${e.toString()}');
      }
      return '';
    }
  }

  static String formatDate2(DateTime? date, String pattern) {
    if (date == null) {
      return '';
    } else {
      try {
        String formatted = DateFormat(pattern, 'ko_KR').format(date);
        return formatted;
      } catch (e) {
        cprint('e =================== ${e.toString()}');
      }
      return '';
    }
  }

  /// 상단 60.h(제목·닫기) + 하단 위젯 구조. Get.dialog로 띄움.
  static void showWidgetDialog({
    required BuildContext context,
    required String title,
    required Widget child,
    double? width,
    double? height,
    bool barrierDismissible = true,
  }) {
    Get.dialog(
      barrierDismissible: barrierDismissible,
      Builder(
        builder: (ctx) {
          final size = MediaQuery.of(ctx).size;
          final w = width ?? size.width * 0.5;
          final h = height ?? size.height - 24;
          return Dialog(
            backgroundColor: Colors.white,
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              width: w,
              height: h,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 60.h,
                    child: Row(
                      children: [
                        SizedBox(width: 60.w),
                        Expanded(
                          child: Center(
                            child: CText(
                              text: title,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 60.w,
                          child: CGestureDetector(
                            onTap: () {
                              Get.back();
                            },
                            child: Container(
                              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                              child: const Icon(Icons.close),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(child: ClipRect(child: child)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// 공통 팝업(메시지·버튼).
  static void showDialog({
    String? message,
    String? messageIndex,
    String? warningMessage,
    String? warningMessageIndex,
    int buttonNum = 2,
    String? confirmButtonTitle,
    String? neutralButtonTitle,
    String? negativeButtonTitle,
    bool isBackButtonClose = true,
    Color? bottomNavigationColor,
    Function()? onConfirmClick,
    Function()? onNeutralClick,
    Function()? onNegativeClick,
    String? popupIcon,
    bool isIconVisible = true,
    double? messageFontSize,
    double? warningMessageFontSize,
    double? buttonTextSize,
    double? buttonHeight,
    Color? confirmButtonColor,
    Color? negativeButtonColor,
    EdgeInsetsGeometry? dialogPadding,
    BoxConstraints? dialogConstrains,
    TextAlign messageAlign = TextAlign.center,
  }) {
    Get.dialog(
      transitionDuration: const Duration(milliseconds: 100),
      barrierDismissible: false,
      commonPopup(
        message: message,
        warningMessage: warningMessage,
        buttonNum: buttonNum,
        confirmButtonTitle: confirmButtonTitle,
        neutralButtonTitle: neutralButtonTitle,
        negativeButtonTitle: negativeButtonTitle,
        confirmButtonColor: confirmButtonColor,
        negativeButtonColor: negativeButtonColor,
        isBackButtonClose: isBackButtonClose,
        messageFontSize: messageFontSize,
        warningMessageFontSize: warningMessageFontSize,
        buttonTextSize: buttonTextSize,
        buttonHeight: buttonHeight,
        messageAlign: messageAlign,
        onConfirmClick: onConfirmClick,
        onNeutralClick: onNeutralClick,
        onNegativeClick: onNegativeClick,
        dialogPadding: dialogPadding,
        dialogConstrains: dialogConstrains,
        // message:
        //     'aslkdjlskadjflksdjflksadfl;kjasdl;kfjsadlkj;lsadkjfl;ksdjfl;ksajfl;ksdjfl;ksaj;lskjs;lkdfjjsdalkjsldakjfl;ksajfl;ksdaflksdjflksjaflkjsadlkfjsadlkfjsdalkfjsladkjflsdakjflsdkjflsadkjflksadflk',
      ),
    );
  }
}
