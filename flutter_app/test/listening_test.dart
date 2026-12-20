import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/screens/language/listening_screen.dart';

void main() {
  testWidgets('listening screen matches prototype player questions and history',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: ListeningScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('英语听力训练'), findsOneWidget);
    expect(find.text('Unit 1 · 难度 Lv.2 · 85 WPM'), findsOneWidget);
    expect(find.text('单词听写'), findsOneWidget);
    expect(find.text('句子理解'), findsOneWidget);
    expect(find.text('短对话理解'), findsOneWidget);
    expect(find.text('短文理解'), findsOneWidget);
    expect(find.text('跟读模仿'), findsOneWidget);
    expect(find.text('短对话 · Tom and Lucy'), findsOneWidget);
    expect(find.text('0:18'), findsWidgets);
    expect(find.text('0:07'), findsOneWidget);
    expect(find.text('播放中'), findsOneWidget);
    expect(find.text('语速'), findsOneWidget);
    expect(find.text('0.75x'), findsOneWidget);
    expect(find.text('1.0x'), findsOneWidget);
    expect(find.text('理解题 1/2'), findsOneWidget);
    expect(find.text('Where is Tom going?'), findsOneWidget);
    expect(find.text('To the library.'), findsOneWidget);
    expect(find.text('To the park.'), findsOneWidget);
    expect(find.text('To the zoo.'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('听写题'), findsOneWidget);
    expect(find.text('Write down the word you hear:'), findsOneWidget);
    expect(find.text('library'), findsOneWidget);
    expect(find.text('提交'), findsOneWidget);
    expect(find.text('听力历史正确率'), findsOneWidget);
    expect(find.text('正确率 > 90% 自动升级'), findsOneWidget);
    expect(find.text('本周 92%'), findsOneWidget);
  });
}
