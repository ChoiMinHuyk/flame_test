import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_package_montessori2/src/custom/custom_text.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'custom_gesture.dart';
// import 'package:iscreamcall/ui/custom/custom_inkwell.dart';
// import 'package:iscreamcall/ui/custom/custom_text.dart';

Widget commonPopup({
  String? message,
  String? warningMessage,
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
  // var titleTextSize = 18.sp;
  // var messageTextSize = 14.sp;

  // var buttonHeight = rotateC.rotateType.value == RotateType.portrait ? 40.h : 65.h;
  // var buttonTextSize = buttonFontSize ?? 17.sp;

  return AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: bottomNavigationColor ?? const Color(0xff000000),
      systemNavigationBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
    child: PopScope(
      onPopInvokedWithResult: (didPop, result) {},
      canPop: isBackButtonClose,
      // onWillPop: () {
      //   return Future.value(isBackButtonClose);
      // },
      child: Dialog(
        backgroundColor: Colors.white,
        insetPadding: EdgeInsets.fromLTRB(0, 0, 0, 0),
        alignment: Alignment.center,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
        child: Container(
          // color: Colors.amber,
          // width: 900.r,
          padding:
              dialogPadding ??
              EdgeInsets.fromLTRB(30.r, 25.r, 30.r, 30.r), // EdgeInsets.fromLTRB(45.r, 40.r, 45.r, 45.r),
          constraints:
              dialogConstrains ??
              BoxConstraints(maxWidth: 525.w, minWidth: 525.w), // BoxConstraints(maxWidth: 800.w, minWidth: 800.w),
          child: IntrinsicWidth(
            // constraints: BoxConstraints(maxWidth: 300.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  color: Colors.white,
                  child: Column(
                    children: [
                      // Visibility(
                      //   visible: isIconVisible,
                      //   child: Image.asset(popupIcon ?? (isPositive ? 'assets/images/img_positive_icon.png' : 'assets/images/img_negative_icon.png'), width: 27.r, height: 27.r),
                      // ),
                      // SizedBox(height: 20.h),
                      // title != null
                      //     ? CText(text: title, fontColor: const Color(0xff000000), fontSize: titleTextSize, textAlign: TextAlign.center, overflow: TextOverflow.visible)
                      //     : Container(),
                      // SizedBox(height: title != null ? 15.h : 0),
                      Container(
                        padding: EdgeInsets.only(left: 15.r, right: 15.r),
                        child: CText(
                          text: message ?? '',
                          fontColor: const Color(0xff000000),
                          fontSize: messageFontSize ?? 18.sp,
                          textAlign: messageAlign,
                          fontWeight: FontWeight.w600,
                          overflow: TextOverflow.visible,
                        ),
                      ),
                      (warningMessage != null) ? Padding(padding: EdgeInsets.only(top: 10.r)) : Container(),
                      (warningMessage != null)
                          ? CText(
                              text: warningMessage,
                              fontColor: const Color(0xffff0000),
                              fontSize: warningMessageFontSize ?? 15.sp,
                              fontWeight: FontWeight.w600,
                            )
                          : Container(),
                    ],
                  ),
                ),
                // Divider(color: const Color(0xffc0c0c0), height: 2.r, thickness: 1),
                SizedBox(height: 30.r),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Visibility(
                        visible: buttonNum > 1 ? true : false,
                        child: Expanded(
                          child: CGestureDetector(
                            onTap: () {
                              Get.back();
                              if (onNegativeClick != null) {
                                onNegativeClick();
                              }
                            },
                            child: Container(
                              height: buttonHeight ?? 65.h,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10.r),
                                color: negativeButtonColor ?? Color(0xffd6d6d6),
                              ),
                              child: CText(
                                text: negativeButtonTitle ?? '취소',
                                fontColor: const Color(0xffffffff),
                                fontSize: buttonTextSize ?? 17.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Visibility(
                        visible: buttonNum > 1 ? true : false,
                        child: VerticalDivider(color: Colors.transparent, width: 10.r),
                      ),
                      Visibility(
                        visible: buttonNum > 2 ? true : false,
                        child: Expanded(
                          child: CGestureDetector(
                            onTap: () {
                              Get.back();
                              if (onNeutralClick != null) {
                                onNeutralClick();
                              }
                            },
                            child: Container(
                              height: buttonHeight ?? 65.h,
                              alignment: Alignment.center,
                              child: CText(
                                text: neutralButtonTitle ?? '나중에',
                                fontColor: const Color(0xff000000),
                                fontSize: buttonTextSize ?? 17.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Visibility(
                        visible: buttonNum > 2 ? true : false,
                        child: VerticalDivider(color: Colors.transparent, width: 10.r),
                      ),
                      Expanded(
                        child: CGestureDetector(
                          onTap: () async {
                            Get.back();
                            if (onConfirmClick != null) {
                              onConfirmClick();
                            }
                          },
                          child: Container(
                            // color: Colors.amber,
                            margin: buttonNum == 1 ? EdgeInsets.only(left: 20.w, right: 20.w) : null,
                            height: buttonHeight ?? 65.h,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10.r),
                              color: confirmButtonColor ?? Color(0xff0088ff),
                            ),
                            child: CText(
                              text: confirmButtonTitle ?? '확인',
                              fontColor: const Color(0xffffffff),
                              fontSize: buttonTextSize ?? 17.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
