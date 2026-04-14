import 'package:flutter/material.dart';
import 'package:flutter_package_montessori2/src/common/theme/question_app_bar_theme.dart';
import 'package:flutter_package_montessori2/src/constants/montessori_question_shell_constants.dart';
import 'package:flutter_package_montessori2/src/custom/custom_text.dart';
import 'package:flutter_package_montessori2/src/models/question_header.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 공통 `AppBar` 스타일(단일 제목·액션).
class CustomAppbar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppbar({super.key, this.title, this.actions, this.leading});

  final String? title;
  final List<Widget>? actions;
  final Widget? leading;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: leading,
      title: title != null ? CText(text: title!) : null,
      actions: actions,
    );
  }
}

/// 문항 상단 앱바(좌: 진행, 중: 제목, 우: 되돌리기·닫기).
class CustomQuestionAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomQuestionAppBar({
    super.key,
    required this.header,
    required this.currentDisplayIndex,
    required this.totalQuestions,
    required this.onUndo,
    required this.onClosePressed,
  });

  final QuestionHeader header;
  final int currentDisplayIndex;
  final int totalQuestions;
  final VoidCallback onUndo;
  final VoidCallback onClosePressed;

  @override
  Size get preferredSize => Size.fromHeight(72.h);

  @override
  Widget build(BuildContext context) {
    final denom =
        header.progressDenominatorOverride ?? totalQuestions.clamp(1, 9999);
    final numer = header.progressNumeratorOverride ?? currentDisplayIndex;

    return Material(
      color: QuestionAppBarTheme.barBackground,
      elevation: 0,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 72.h,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: QuestionAppBarTheme.divider),
            ),
          ),
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Row(
            children: [
              _LeftProgress(
                numerator: numer,
                denominator: denom,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: CText(
                    text: header.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.start,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    fontColor: QuestionAppBarTheme.titleColor,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              _Actions(
                showUndo: MontessoriQuestionShellConstants.showUndo,
                showClose: MontessoriQuestionShellConstants.showClose,
                onUndo: onUndo,
                onClosePressed: onClosePressed,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LeftProgress extends StatelessWidget {
  const _LeftProgress({
    required this.numerator,
    required this.denominator,
  });

  final int numerator;
  final int denominator;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120.w,
      height: 56.h,
      decoration: BoxDecoration(
        color: QuestionAppBarTheme.leftBlockBlue,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.extension, color: Colors.white, size: 28.sp),
          SizedBox(width: 8.w),
          CText(
            text: '$numerator / $denominator',
            fontColor: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 16.sp,
            overflow: TextOverflow.visible,
          ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.showUndo,
    required this.showClose,
    required this.onUndo,
    required this.onClosePressed,
  });

  final bool showUndo;
  final bool showClose;
  final VoidCallback onUndo;
  final VoidCallback onClosePressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showUndo)
          TextButton.icon(
            onPressed: onUndo,
            icon: Icon(
              Icons.restart_alt,
              size: 22.sp,
              color: QuestionAppBarTheme.titleColor,
            ),
            label: CText(
              text: '되돌리기',
              fontSize: 14.sp,
              fontColor: QuestionAppBarTheme.titleColor,
            ),
          ),
        if (showClose)
          IconButton(
            tooltip: '닫기',
            onPressed: onClosePressed,
            icon: Icon(Icons.close, size: 26.sp),
            color: QuestionAppBarTheme.titleColor,
          ),
      ],
    );
  }
}
