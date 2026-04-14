import 'package:flutter/material.dart';
import 'package:flutter_package_montessori2/src/custom/custom_text.dart';
import 'package:flutter_package_montessori2/src/models/telemetry_snapshot.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

/// 차시 완료 후 세션에 수집한 문항별 텔레메트리를 보여준다.
class ResultPage extends StatelessWidget {
  const ResultPage({super.key, required this.sessionSnapshots});

  final List<TelemetrySnapshot> sessionSnapshots;

  static String _fmt(Object? v) {
    if (v == null) return '-';
    return v.toString();
  }

  static String _fmtMsToSec(Object? v) {
    if (v == null) return '-';
    if (v is num) {
      return '${(v / 1000).toStringAsFixed(1)}s';
    }
    final parsed = num.tryParse(v.toString());
    if (parsed == null) return '-';
    return '${(parsed / 1000).toStringAsFixed(1)}s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 56.sp),
              SizedBox(height: 12.h),
              CText(text: '차시를 완료했습니다.', fontSize: 22.sp, fontWeight: FontWeight.bold),
              SizedBox(height: 8.h),
              CText(text: '문항별 기록', fontSize: 16.sp, fontWeight: FontWeight.w600),
              SizedBox(height: 12.h),
              Expanded(
                child: sessionSnapshots.isEmpty
                    ? Center(
                        child: CText(text: '표시할 기록이 없습니다.', fontSize: 15.sp),
                      )
                    : ListView.separated(
                        itemCount: sessionSnapshots.length,
                        separatorBuilder: (context, _) => SizedBox(height: 10.h),
                        itemBuilder: (context, i) {
                          final s = sessionSnapshots[i];
                          return Card(
                            child: Padding(
                              padding: EdgeInsets.all(12.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CText(
                                    text: '문항 ${_fmt(s['questionId'])}',
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  SizedBox(height: 6.h),
                                  CText(
                                    text:
                                        '결과: ${_fmt(s['result'])} · 점수: ${_fmt(s['score'])} · '
                                        '반응: ${_fmtMsToSec(s['reactionTimeMs'])} · '
                                        '소요: ${_fmtMsToSec(s['elapsedTimeMs'])} · '
                                        '오반응수: ${_fmt(s['incorrectCount'])} · '
                                        '정반응수: ${_fmt(s['correctCount'])}',
                                    fontSize: 13.sp,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              FilledButton(
                onPressed: Get.back,
                child: CText(text: '돌아가기', fontSize: 16.sp, fontColor: Theme.of(context).colorScheme.onPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
