import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/exam_report.dart';
import 'package:k12_student/screens/exam/exam_diagnose_screen.dart';

Future<void> _phoneSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('exam upload screen matches prototype copy and sources',
      (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: ExamDiagnoseScreen(
          diagnose: () async => ExamDiagnosisResult.fromJson({
            'report': {
              'exam_title': '三年级数学期中考试',
              'student_score': 1,
              'total_score': 2,
            },
            'plan': {'immediate_actions': []},
          }),
          textbookName: '人教版数学三年级上册',
        ),
      ),
    );

    expect(find.text('上传试卷'), findsOneWidget);
    expect(find.text('诊断记录'), findsOneWidget);
    expect(find.text('拍下试卷，看看哪里还要加油'), findsOneWidget);
    expect(find.text('我会帮你找出薄弱的知识点，并安排巩固练习。'), findsOneWidget);
    expect(find.text('把试卷放进框里，拍清楚一点'), findsOneWidget);
    expect(find.text('支持拍照、相册图片和 PDF 文件'), findsOneWidget);
    expect(find.text('拍照'), findsOneWidget);
    expect(find.text('相册'), findsOneWidget);
    expect(find.text('PDF'), findsOneWidget);
    expect(find.text('这份试卷属于哪本教材？'), findsOneWidget);
    expect(find.text('人教版数学三年级上册'), findsOneWidget);
    expect(find.text('当前正在学习的教材'), findsOneWidget);
    expect(find.text('试卷名称（可以不填）'), findsOneWidget);
    expect(find.text('开始分析'), findsOneWidget);
    expect(find.text('大约 30 秒完成，照片只用于分析试卷'), findsOneWidget);
  });

  testWidgets('start analysis runs diagnose and opens the report', (tester) async {
    await _phoneSurface(tester);
    var diagnosed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: ExamDiagnoseScreen(
          diagnose: () async {
            diagnosed = true;
            return ExamDiagnosisResult.fromJson({
              'report': {
                'exam_title': '三年级数学期中考试',
                'student_score': 1,
                'total_score': 2,
                'kp_breakdown': [
                  {
                    'kp_id': 'pep-m3-u1-k2',
                    'kp_name': '时间单位的换算',
                    'weakness_level': 'critical',
                    'accuracy': 0.0,
                  }
                ],
              },
              'plan': {
                'immediate_actions': [
                  {
                    'kp_id': 'pep-m3-u1-k2',
                    'kp_name': '时间单位的换算',
                    'action_type': 'relearn',
                    'description': '巩固薄弱知识点：时间单位的换算',
                  }
                ],
              },
            });
          },
        ),
      ),
    );

    await tester.ensureVisible(find.text('开始分析'));
    await tester.tap(find.text('开始分析'));
    await tester.pumpAndSettle();

    expect(diagnosed, isTrue);
    expect(find.text('三年级数学期中考试'), findsOneWidget);
    expect(find.textContaining('1 / 2'), findsOneWidget);
  });

  testWidgets('choosing a photo source marks the exam as ready to parse',
      (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: ExamDiagnoseScreen(
          diagnose: () async => ExamDiagnosisResult.fromJson({
            'report': {
              'exam_title': '三年级数学期中考试',
              'student_score': 1,
              'total_score': 2,
            },
            'plan': {'immediate_actions': []},
          }),
        ),
      ),
    );

    await tester.tap(find.text('拍照'));
    await tester.pump();
    expect(find.text('已选择拍照试卷'), findsOneWidget);
  });
}
