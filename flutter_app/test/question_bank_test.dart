import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/screens/errors/question_bank_screen.dart';

void main() {
  testWidgets('question bank matches prototype import form and library list',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: QuestionBankScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('错题管理'), findsOneWidget);
    expect(find.text('题库 18 题'), findsOneWidget);
    expect(find.text('错题本'), findsOneWidget);
    expect(find.text('题库'), findsOneWidget);
    expect(find.text('练习计划'), findsOneWidget);
    expect(find.text('标签管理'), findsOneWidget);
    expect(find.text('导入新题'), findsOneWidget);
    expect(find.text('家长 / 老师可导入'), findsOneWidget);
    expect(find.textContaining('批量导入'), findsOneWidget);
    expect(find.text('手动录入新题'), findsOneWidget);
    expect(find.text('手动录入'), findsOneWidget);
    expect(find.text('轻量表单'), findsOneWidget);
    expect(find.text('题目内容'), findsOneWidget);
    expect(find.text('一根绳子长 12 米，剪去 1/3，还剩多少米？'), findsOneWidget);
    expect(find.text('标准答案'), findsOneWidget);
    expect(find.text('8 米'), findsOneWidget);
    expect(find.text('选择标签'), findsOneWidget);
    expect(find.text('家长导入'), findsWidgets);
    expect(find.text('中等'), findsWidgets);
    expect(find.text('＋ 添加标签'), findsOneWidget);
    expect(find.text('保存到题库'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('已导入题库'), findsOneWidget);
    expect(find.text('筛选 ▾'), findsOneWidget);
    expect(find.textContaining('一根绳子长 12 米'), findsWidgets);
    expect(find.textContaining('小明有 48 颗糖'), findsOneWidget);
    expect(find.textContaining('一个长方形周长 36 cm'), findsOneWidget);
    expect(find.text('未作答'), findsWidgets);
    expect(find.text('分配到练习计划'), findsWidgets);
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('课程'), findsOneWidget);
  });

  testWidgets('saving a manual question writes it to the bank', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var saved = '';
    await tester.pumpWidget(
      MaterialApp(
        home: QuestionBankScreen(
          saveQuestion: ({
            required String questionText,
            required String correctAnswer,
          }) async {
            saved = '$questionText|$correctAnswer';
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('保存到题库'));
    await tester.tap(find.text('保存到题库'));
    await tester.pumpAndSettle();
    expect(saved, '一根绳子长 12 米，剪去 1/3，还剩多少米？|8 米');
  });
}
