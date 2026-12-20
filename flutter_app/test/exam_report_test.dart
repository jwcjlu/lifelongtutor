import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/exam_report.dart';
import 'package:k12_student/screens/exam/exam_report_screen.dart';

void main() {
  test('parses exam diagnosis payload', () {
    final result = ExamDiagnosisResult.fromJson({
      'report': {
        'exam_title': '三年级数学期中考试',
        'student_score': 1,
        'total_score': 2,
        'critical_kp_count': 1,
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
    expect(result.examTitle, '三年级数学期中考试');
    expect(result.studentScore, 1);
    expect(result.weakPoints.single.name, '时间单位的换算');
    expect(result.actions.single.actionType, 'relearn');
  });

  testWidgets('exam report screen shows score and weak knowledge point', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ExamReportScreen(
          result: ExamDiagnosisResult.fromJson({
            'report': {
              'exam_title': '三年级数学期中考试',
              'student_score': 1,
              'total_score': 2,
              'critical_kp_count': 1,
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
          }),
        ),
      ),
    );
    expect(find.text('三年级数学期中考试'), findsOneWidget);
    expect(find.textContaining('1 / 2'), findsOneWidget);
    expect(find.text('时间单位的换算'), findsWidgets);
    expect(find.textContaining('巩固薄弱知识点'), findsOneWidget);
  });

  testWidgets('exam report matches prototype heatmap advice and plan button',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: ExamReportScreen(
          result: ExamDiagnosisResult.fromJson({
            'report': {
              'exam_title': '三年级数学期中考试',
              'student_score': 86,
              'total_score': 100,
              'critical_kp_count': 1,
              'kp_breakdown': [
                {
                  'kp_id': 'pep-m3-u2-k2',
                  'kp_name': '万以内的进位加法',
                  'weakness_level': 'critical',
                  'accuracy': 0.4,
                },
                {
                  'kp_id': 'pep-m3-u2-k3',
                  'kp_name': '万以内的退位减法',
                  'weakness_level': 'moderate',
                  'accuracy': 0.67,
                },
              ],
            },
            'plan': {
              'immediate_actions': [
                {
                  'kp_id': 'pep-m3-u2-k2',
                  'kp_name': '万以内的进位加法',
                  'action_type': 'relearn',
                  'description': '巩固薄弱知识点：万以内的进位加法',
                }
              ],
            },
          }),
        ),
      ),
    );

    expect(find.text('诊断报告'), findsOneWidget);
    expect(find.text('三年级数学期中考试'), findsOneWidget);
    expect(find.textContaining('86'), findsWidgets);
    expect(find.text('正确率'), findsOneWidget);
    expect(find.text('知识点热力图'), findsOneWidget);
    expect(find.text('严重'), findsWidgets);
    expect(find.text('中等'), findsWidgets);
    expect(find.text('轻微'), findsOneWidget);
    expect(find.text('掌握'), findsOneWidget);
    expect(find.text('需要加油的知识点'), findsOneWidget);
    expect(find.text('万以内的进位加法'), findsWidgets);
    expect(find.textContaining('看错题精讲'), findsWidgets);
    expect(find.text('李老师的建议'), findsOneWidget);
    expect(find.text('一键生成巩固计划'), findsOneWidget);
    expect(find.text('计划会加入首页的“待完成”'), findsOneWidget);
  });
}
