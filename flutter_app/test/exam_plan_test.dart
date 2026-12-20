import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/exam_report.dart';
import 'package:k12_student/screens/exam/exam_plan_screen.dart';
import 'package:k12_student/screens/exam/exam_report_screen.dart';

Future<void> _phoneSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('exam plan matches prototype tasks and review schedule',
      (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(
      const MaterialApp(
        home: ExamPlanScreen(),
      ),
    );

    expect(find.text('巩固计划'), findsOneWidget);
    expect(find.text('根据期中试卷为你安排'), findsOneWidget);
    expect(find.text('5 个任务 · 约 55 分钟'), findsOneWidget);
    expect(find.text('建议 12 月 26 日前完成'), findsOneWidget);
    expect(find.text('立即巩固'), findsOneWidget);
    expect(find.text('复习日程'), findsOneWidget);
    expect(find.text('重新学习'), findsOneWidget);
    expect(find.text('万以内的进位加法'), findsOneWidget);
    expect(find.text('针对性练习'), findsOneWidget);
    expect(find.text('小测验'), findsOneWidget);
    expect(find.text('开始'), findsWidgets);
    expect(find.text('接下来的复习日程'), findsOneWidget);
    expect(find.text('按记忆规律自动安排'), findsOneWidget);
    expect(find.text('明天'), findsOneWidget);
    expect(find.textContaining('复习：万以内的进位加法'), findsOneWidget);
  });

  testWidgets('report plan button opens consolidation plan', (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: ExamReportScreen(
          result: ExamDiagnosisResult.fromJson({
            'report': {
              'exam_title': '三年级数学期中考试',
              'student_score': 86,
              'total_score': 100,
            },
            'plan': {'immediate_actions': []},
          }),
        ),
      ),
    );

    await tester.ensureVisible(find.text('一键生成巩固计划'));
    await tester.tap(find.text('一键生成巩固计划'));
    await tester.pumpAndSettle();

    expect(find.text('巩固计划'), findsOneWidget);
    expect(find.text('5 个任务 · 约 55 分钟'), findsOneWidget);
  });
}
