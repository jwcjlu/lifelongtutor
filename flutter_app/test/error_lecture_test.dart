import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/error_lecture.dart';
import 'package:k12_student/models/variant_grade.dart';
import 'package:k12_student/models/error_record.dart';
import 'package:k12_student/screens/errors/error_book_screen.dart';
import 'package:k12_student/screens/errors/error_lecture_screen.dart';

void main() {
  test('parses lecture payload with filled steps', () {
    final lecture = ErrorLecture.fromJson({
      'question_id': 'q1',
      'status': 'reviewing',
      'lecture': {
        'subject': 'math',
        'strategy': 'step_decompose',
        'question_preview': '368 + 257 = ?',
        'student_answer': '615',
        'correct_answer': '625',
        'error_type': 'calculation_step',
        'steps': [
          {
            'order': 1,
            'step_type': 'error_location',
            'instruction': '指出具体哪一步错了',
            'content': '你的答案是 615，正确答案是 625。',
          },
          {
            'order': 5,
            'step_type': 'variant_practice',
            'instruction': '给一道同类题',
            'content': '请独立完成一道同类数学题。',
          },
        ],
      },
    });
    expect(lecture.questionId, 'q1');
    expect(lecture.studentAnswer, '615');
    expect(lecture.correctAnswer, '625');
    expect(lecture.steps.first.content, contains('615'));
    expect(lecture.steps.last.stepType, 'variant_practice');
  });

  test('parses variant practice from lecture payload', () {
    final lecture = ErrorLecture.fromJson({
      'question_id': 'q1',
      'status': 'reviewing',
      'lecture': {
        'question_preview': '368 + 257 = ?',
        'student_answer': '615',
        'correct_answer': '625',
        'steps': [],
        'variant': {
          'prompt': '369 + 257 = ?',
          'expected_answer': '626',
        },
      },
    });
    expect(lecture.variantPrompt, '369 + 257 = ?');
    expect(lecture.variantExpectedAnswer, '626');
  });

  testWidgets('lecture screen shows answers and lecture steps', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ErrorLectureScreen(
          loadLecture: () async => ErrorLecture.fromJson({
            'question_id': 'q1',
            'status': 'reviewing',
            'lecture': {
              'subject': 'math',
              'strategy': 'step_decompose',
              'question_preview': '368 + 257 = ?',
              'student_answer': '615',
              'correct_answer': '625',
              'error_type': 'calculation_step',
              'steps': [
                {
                  'order': 1,
                  'step_type': 'error_location',
                  'instruction': '指出具体哪一步错了',
                  'content': '你的答案是 615，正确答案是 625。',
                },
                {
                  'order': 6,
                  'step_type': 'self_check_hint',
                  'instruction': '教学生怎么检查',
                  'content': '做完后用 625 对照检查。',
                },
              ],
            },
          }),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('错题精讲'), findsOneWidget);
    expect(find.textContaining('615'), findsWidgets);
    expect(find.textContaining('625'), findsWidgets);
    expect(find.textContaining('你的答案是 615'), findsOneWidget);
    expect(find.textContaining('做完后用 625 对照检查'), findsOneWidget);
  });

  testWidgets('error book can open lecture from a listed item', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var openedId = '';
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
            return const ErrorRecord(
              questionId: 'q1',
              questionPreview: '368+257',
              subject: 'math',
              kpId: 'pep-m3-u4-k2',
              status: 'reviewing',
            );
          },
          onOpenLecture: (questionId) {
            openedId = questionId;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    await tester.tap(find.text('368+257'));
    await tester.pumpAndSettle();
    expect(openedId, 'q1');
  });

  testWidgets('lecture screen submits variant answer and shows consolidated',
      (tester) async {
    var submitted = '';
    await tester.pumpWidget(
      MaterialApp(
        home: ErrorLectureScreen(
          loadLecture: () async => ErrorLecture.fromJson({
            'question_id': 'q1',
            'status': 'reviewing',
            'lecture': {
              'question_preview': '368 + 257 = ?',
              'student_answer': '615',
              'correct_answer': '625',
              'steps': [
                {
                  'order': 5,
                  'step_type': 'variant_practice',
                  'instruction': '给一道同类题',
                  'content': '请独立完成一道同类数学题。',
                },
              ],
              'variant': {
                'prompt': '369 + 257 = ?',
                'expected_answer': '626',
              },
            },
          }),
          submitVariant: (answer) async {
            submitted = answer;
            return const VariantGradeResult(
              correct: true,
              status: 'consolidated',
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('369 + 257 = ?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '626');
    await tester.tap(find.text('提交变式练习'));
    await tester.pumpAndSettle();
    expect(submitted, '626');
    expect(find.textContaining('已巩固'), findsOneWidget);
  });

  testWidgets('lecture screen can request teacher speech', (tester) async {
    var spoken = '';
    await tester.pumpWidget(
      MaterialApp(
        home: ErrorLectureScreen(
          loadLecture: () async => ErrorLecture.fromJson({
            'question_id': 'q1',
            'status': 'reviewing',
            'lecture': {
              'question_preview': '368 + 257 = ?',
              'student_answer': '615',
              'correct_answer': '625',
              'steps': [
                {
                  'order': 1,
                  'step_type': 'error_location',
                  'instruction': '指出具体哪一步错了',
                  'content': '你的答案是 615，正确答案是 625。',
                },
              ],
            },
          }),
          speakLecture: (text) async {
            spoken = text;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('朗读精讲'));
    await tester.pumpAndSettle();
    expect(spoken, contains('615'));
  });

  testWidgets('lecture screen matches prototype review steps and variant card',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: ErrorLectureScreen(
          loadLecture: () async => ErrorLecture.fromJson({
            'question_id': 'q1',
            'status': 'reviewing',
            'lecture': {
              'subject': 'math',
              'strategy': 'step_decompose',
              'question_preview': '计算：368 + 257 = ?',
              'student_answer': '615',
              'correct_answer': '625',
              'steps': [
                {
                  'order': 1,
                  'step_type': 'error_location',
                  'instruction': '指出具体哪一步错了',
                  'content': '你算到个位 8 + 7 时，写了 5，但忘了向十位进 1。',
                },
                {
                  'order': 2,
                  'step_type': 'knowledge_recall',
                  'instruction': '回顾知识点',
                  'content': '满十进一：个位相加满 10，就向十位进 1。',
                },
                {
                  'order': 6,
                  'step_type': 'self_check_hint',
                  'instruction': '教学生怎么检查',
                  'content': '做完用减法反向验证。',
                },
              ],
              'variant': {
                'prompt': '练一道类似的题：37 + 48 = ?',
                'expected_answer': '85',
              },
            },
          }),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('错题精讲'), findsOneWidget);
    expect(find.textContaining('逐步分解讲解'), findsOneWidget);
    expect(find.textContaining('错题回顾'), findsOneWidget);
    expect(find.text('收起'), findsOneWidget);
    expect(find.text('计算：368 + 257 = ?'), findsOneWidget);
    expect(find.text('你的答案：615'), findsOneWidget);
    expect(find.text('正确答案：625'), findsOneWidget);
    expect(find.textContaining('第1步'), findsOneWidget);
    expect(find.textContaining('定位错误'), findsOneWidget);
    expect(find.textContaining('第5步'), findsOneWidget);
    expect(find.textContaining('变式练习'), findsWidgets);
    expect(find.text('练一道类似的题：37 + 48 = ?'), findsOneWidget);
    expect(find.text('写下你的答案'), findsOneWidget);
    expect(find.textContaining('自查提示'), findsOneWidget);
  });
}
