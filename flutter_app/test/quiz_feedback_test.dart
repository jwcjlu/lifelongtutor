import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/quiz_card.dart';
import 'package:k12_student/screens/lesson_player/quiz_feedback_screen.dart';

Future<void> _phoneSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  const quiz = QuizCard(
    questionId: 'q-1',
    prompt: '计算：529 + 386 = ?',
    questionType: 'choice',
    options: [
      QuizOption(label: 'A', body: '815'),
      QuizOption(label: 'B', body: '905'),
      QuizOption(label: 'C', body: '915'),
      QuizOption(label: 'D', body: '925'),
    ],
  );

  testWidgets('quiz feedback matches prototype question and correct result',
      (tester) async {
    await _phoneSurface(tester);
    var next = false;
    await tester.pumpWidget(
      MaterialApp(
        home: QuizFeedbackScreen(
          quiz: quiz,
          selectedLabel: 'B',
          grade: const GradeResult(
            questionId: 'q-1',
            isCorrect: true,
            explanation: '9 + 6 = 15 进 1，2 + 8 + 1 = 11 进 1',
          ),
          knowledgePoint: '万以内的进位加法',
          mastery: 0.86,
          onNext: () => next = true,
        ),
      ),
    );

    expect(find.text('程序型知识点 · 需要答对 90%'), findsOneWidget);
    expect(find.text('计算：529 + 386 = ?'), findsOneWidget);
    expect(find.text('可以用竖式算一算，注意进位。'), findsOneWidget);
    expect(find.text('815'), findsOneWidget);
    expect(find.text('905'), findsOneWidget);
    expect(find.text('答对啦，真棒！'), findsOneWidget);
    expect(find.text('+5 经验值'), findsOneWidget);
    expect(find.textContaining('万以内的进位加法'), findsWidgets);
    expect(find.text('86%'), findsOneWidget);
    expect(find.text('掌握线 90%'), findsOneWidget);
    expect(find.text('小火的开心值涨啦！'), findsOneWidget);
    expect(find.text('下一题'), findsOneWidget);

    await tester.tap(find.text('下一题'));
    await tester.pump();
    expect(next, isTrue);
  });
}
