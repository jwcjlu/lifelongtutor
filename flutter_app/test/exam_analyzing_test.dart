import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/screens/exam/exam_analyzing_screen.dart';

Future<void> _phoneSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('exam analyzing screen matches prototype steps and tip',
      (tester) async {
    await _phoneSurface(tester);
    var openedReport = false;
    await tester.pumpWidget(
      MaterialApp(
        home: ExamAnalyzingScreen(
          examTitle: '三年级数学期中考试',
          textbookLabel: '人教版数学三上',
          teacherName: '李老师',
          onOpenReport: () => openedReport = true,
        ),
      ),
    );

    expect(find.text('正在分析试卷'), findsOneWidget);
    expect(find.text('李老师正在认真看你的试卷'), findsOneWidget);
    expect(find.text('三年级数学期中考试 · 人教版数学三上'), findsOneWidget);
    expect(find.text('识别试卷上的题目'), findsOneWidget);
    expect(find.text('读懂每道题考什么'), findsOneWidget);
    expect(find.text('对应到教材知识点'), findsOneWidget);
    expect(find.text('诊断薄弱环节和错误原因'), findsOneWidget);
    expect(find.text('生成诊断报告'), findsOneWidget);
    expect(find.text('52%'), findsOneWidget);
    expect(find.textContaining('做错的题不是坏事'), findsOneWidget);
    expect(find.text('查看诊断报告 ›'), findsOneWidget);

    await tester.tap(find.text('查看诊断报告 ›'));
    await tester.pump();
    expect(openedReport, isTrue);
  });
}
