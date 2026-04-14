import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CText extends StatelessWidget {
  const CText({
    super.key,
    required this.text,
    this.textAlign,
    this.fontSize,
    this.fontWeight,
    this.fontStyle,
    this.fontColor,
    this.height,
    this.overflow,
    this.maxLines,
  });

  final String text;
  final TextAlign? textAlign;
  final double? fontSize;
  final FontStyle? fontStyle;
  final Color? fontColor;
  final FontWeight? fontWeight;
  final double? height;
  final TextOverflow? overflow;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: 'Pretendard',
        fontSize: fontSize ?? 19.sp,
        fontWeight: fontWeight ?? FontWeight.w500,
        fontStyle: fontStyle,
        color: fontColor,
        height: height,
      ),
    );
  }
}
