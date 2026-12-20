import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/word_entry.dart';
import 'package:k12_student/screens/language/flashcard_screen.dart';

void main() {
  testWidgets('flashcard screen matches prototype card rating and dictation',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: FlashcardScreen(
          word: WordEntry(
            id: 'w_1',
            word: '认真',
            subject: 'chinese',
            memoryStage: 'learning',
            definition: '做事专心，不马虎',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('五维词汇练习 · 3/12'), findsOneWidget);
    expect(find.text('闪卡'), findsOneWidget);
    expect(find.text('听写'), findsOneWidget);
    expect(find.text('正面 · 点击翻面'), findsOneWidget);
    expect(find.text('背诵中'), findsOneWidget);
    expect(find.text('认真'), findsWidgets);
    expect(find.text('rèn zhēn'), findsOneWidget);
    expect(find.text('conscientious · 做事专心，不马虎'), findsOneWidget);
    expect(find.text('例句：小明认真地写作业。'), findsOneWidget);
    expect(find.text('来自 语文三上 · 第一课'), findsOneWidget);
    expect(find.text('记得'), findsOneWidget);
    expect(find.text('间隔 ×2 → 7 天'), findsOneWidget);
    expect(find.text('模糊'), findsOneWidget);
    expect(find.text('间隔不变 → 3 天'), findsOneWidget);
    expect(find.text('忘了'), findsOneWidget);
    expect(find.text('回到 day 0'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('听写模式'), findsOneWidget);
    expect(find.text('听发音写出对应的词'), findsOneWidget);
    expect(find.text('英音'), findsOneWidget);
    expect(find.text('美音'), findsOneWidget);
    expect(find.text('再听一次'), findsOneWidget);
    expect(find.text('播放发音'), findsOneWidget);
    expect(find.text('认'), findsOneWidget);
    expect(find.text('手写 / 拼写输入区'), findsOneWidget);
    expect(find.text('清除'), findsOneWidget);
    expect(find.text('提交'), findsOneWidget);
  });

  testWidgets('flashcard play button speaks the current word', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var spoken = '';
    await tester.pumpWidget(
      MaterialApp(
        home: FlashcardScreen(
          word: const WordEntry(
            id: 'w_1',
            word: '认真',
            subject: 'chinese',
            memoryStage: 'learning',
            definition: '做事专心，不马虎',
          ),
          onSpeak: (text) async {
            spoken = text;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('再听一次'));
    await tester.pumpAndSettle();
    expect(spoken, '认真');
  });
}
