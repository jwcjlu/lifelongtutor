import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/error_record.dart';
import 'package:k12_student/screens/errors/error_book_screen.dart';

void main() {
  test('parses error list payload', () {
    final errors = ErrorRecord.listFromJson({
      'errors': [
        {
          'student_id': 'stu-1',
          'question_id': 'q1',
          'question_preview': '368+257',
          'subject': 'math',
          'kp_id': 'pep-m3-u4-k2',
          'status': 'pending',
          'resolved': 0,
          'review_correct_count': 0,
        }
      ],
    });
    expect(errors.single.questionId, 'q1');
    expect(errors.single.questionPreview, '368+257');
    expect(errors.single.status, 'pending');
    expect(errors.single.statusLabel, '待复习');
  });

  testWidgets('error book lists items and opens lecture to reviewing',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var advancedId = '';
    var advancedEvent = '';
    await tester.pumpWidget(
      MaterialApp(
        home: ErrorBookScreen(
          loadErrors: () async => [
            const ErrorRecord(
              questionId: 'q1',
              questionPreview: '368+257',
              subject: 'math',
              kpId: 'pep-m3-u4-k2',
              status: 'pending',
            ),
          ],
          advanceError: (questionId, event) async {
            advancedId = questionId;
            advancedEvent = event;
            return const ErrorRecord(
              questionId: 'q1',
              questionPreview: '368+257',
              subject: 'math',
              kpId: 'pep-m3-u4-k2',
              status: 'reviewing',
              resolved: 1,
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('错题本'), findsWidgets);
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.text('368+257'), findsOneWidget);
    expect(find.textContaining('待复习'), findsOneWidget);
    await tester.tap(find.text('368+257'));
    await tester.pumpAndSettle();
    expect(advancedId, 'q1');
    expect(advancedEvent, 'opened_lecture');
    expect(find.textContaining('复习中'), findsOneWidget);
  });

  testWidgets('error book matches prototype filters stats list and batch bar',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: ErrorBookScreen(
          loadErrors: () async => const [
            ErrorRecord(
              questionId: 'q1',
              questionPreview: '计算：368 + 257 = ?',
              subject: 'math',
              kpId: 'pep-m3-u4-k2',
              status: 'pending',
            ),
            ErrorRecord(
              questionId: 'q2',
              questionPreview: '3 千米 = ( ) 米',
              subject: 'math',
              kpId: 'pep-m3-u2-k1',
              status: 'reviewing',
            ),
            ErrorRecord(
              questionId: 'q3',
              questionPreview: '一个三角形的内角和是 ( ) 度',
              subject: 'math',
              kpId: 'pep-m3-u5-k1',
              status: 'consolidated',
            ),
            ErrorRecord(
              questionId: 'q4',
              questionPreview: '计算：45 × 6 = ?',
              subject: 'math',
              kpId: 'pep-m3-u3-k1',
              status: 'mastered',
            ),
          ],
          advanceError: (questionId, event) async => const ErrorRecord(
            questionId: 'q1',
            questionPreview: '计算：368 + 257 = ?',
            subject: 'math',
            kpId: 'pep-m3-u4-k2',
            status: 'reviewing',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('错题管理'), findsOneWidget);
    expect(find.text('共 36 道错题'), findsOneWidget);
    expect(find.text('错题本'), findsOneWidget);
    expect(find.text('题库'), findsOneWidget);
    expect(find.text('练习计划'), findsOneWidget);
    expect(find.text('标签管理'), findsOneWidget);
    expect(find.text('学科：数学'), findsOneWidget);
    expect(find.text('知识点'), findsOneWidget);
    expect(find.text('错误类型'), findsOneWidget);
    expect(find.text('来源'), findsOneWidget);
    expect(find.text('状态'), findsOneWidget);
    expect(find.text('统计总览'), findsOneWidget);
    expect(find.text('近 4 周'), findsOneWidget);
    expect(find.textContaining('正确率趋势'), findsOneWidget);
    expect(find.text('78%'), findsOneWidget);
    expect(find.text('错误类型分布'), findsOneWidget);
    expect(find.text('计算错误'), findsWidgets);
    expect(find.text('42%'), findsOneWidget);
    expect(find.text('薄弱知识点 Top 2'), findsOneWidget);
    expect(find.textContaining('万以内进位加法'), findsOneWidget);
    expect(find.textContaining('长度单位换算'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('错题列表'), findsOneWidget);
    expect(find.text('按录入时间 ▾'), findsOneWidget);
    expect(find.text('计算：368 + 257 = ?'), findsOneWidget);
    expect(find.text('待复习'), findsOneWidget);
    expect(find.text('3 千米 = ( ) 米'), findsOneWidget);
    expect(find.text('复习中'), findsOneWidget);
    expect(find.text('已选 2 道'), findsOneWidget);
    expect(find.text('加入练习计划'), findsOneWidget);
    expect(find.text('修改标签'), findsOneWidget);
    expect(find.text('导出 PDF'), findsOneWidget);
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('课程'), findsOneWidget);
  });

  testWidgets('batch actions can add to plan and export pdf', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var planned = <String>[];
    var exported = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: ErrorBookScreen(
          loadErrors: () async => [
            const ErrorRecord(
              questionId: 'q1',
              questionPreview: '368+257',
              subject: 'math',
              kpId: 'pep-m3-u4-k2',
            ),
            const ErrorRecord(
              questionId: 'q2',
              questionPreview: '3千米',
              subject: 'math',
              kpId: 'pep-m3-u3-k1',
            ),
          ],
          advanceError: (questionId, event) async => const ErrorRecord(
            questionId: 'q1',
            questionPreview: '368+257',
            subject: 'math',
            kpId: 'pep-m3-u4-k2',
          ),
          onAddToPlan: (ids) async {
            planned = ids;
          },
          onExportPdf: (ids) async {
            exported = ids;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('加入练习计划'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('导出 PDF'));
    await tester.pumpAndSettle();
    expect(planned, isNotEmpty);
    expect(exported, isNotEmpty);
  });
}
