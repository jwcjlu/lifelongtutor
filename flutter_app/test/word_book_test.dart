import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/word_entry.dart';
import 'package:k12_student/screens/language/word_book_screen.dart';

void main() {
  test('parses word list payload', () {
    final words = WordEntry.listFromJson({
      'words': [
        {
          'id': 'w_1',
          'word': '春天',
          'subject': 'chinese',
          'memory_stage': 'new',
          'definition': '',
        }
      ],
    });
    expect(words.single.word, '春天');
    expect(words.single.memoryStage, 'new');
  });

  testWidgets('word book lists words and records a correct flashcard practice',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var practicedId = '';
    var stage = 'new';
    await tester.pumpWidget(
      MaterialApp(
        home: WordBookScreen(
          loadWords: () async => [
            WordEntry(
              id: 'w_1',
              word: '春天',
              subject: 'chinese',
              memoryStage: stage,
            ),
          ],
          practiceWord: (id) async {
            practicedId = id;
            stage = 'learning';
            return const WordEntry(
              id: 'w_1',
              word: '春天',
              subject: 'chinese',
              memoryStage: 'learning',
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('语言学习'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.text('春天'), findsOneWidget);
    await tester.tap(find.text('春天'));
    await tester.pumpAndSettle();
    expect(find.text('五维词汇练习 · 3/12'), findsOneWidget);
    await tester.tap(find.text('记得'));
    await tester.pumpAndSettle();
    expect(practicedId, 'w_1');
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();
    expect(find.text('背诵中'), findsOneWidget);
  });

  testWidgets('language home matches prototype mastery daily practice and vocab',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: WordBookScreen(
          loadWords: () async => const [
            WordEntry(
              id: 'w_1',
              word: '认真',
              subject: 'chinese',
              memoryStage: 'learning',
              definition: '做事专心，不马虎',
            ),
            WordEntry(
              id: 'w_2',
              word: '勇敢',
              subject: 'chinese',
              memoryStage: 'new',
              definition: '不怕危险和困难',
            ),
            WordEntry(
              id: 'w_3',
              word: '温暖',
              subject: 'chinese',
              memoryStage: 'review',
              definition: '暖和；使人感到亲切',
            ),
            WordEntry(
              id: 'w_4',
              word: '观察',
              subject: 'chinese',
              memoryStage: 'consolidating',
              definition: '仔细地看，察看',
            ),
            WordEntry(
              id: 'w_5',
              word: '快乐',
              subject: 'chinese',
              memoryStage: 'mastered',
              definition: '感到幸福或满意',
            ),
          ],
          practiceWord: (id) async => const WordEntry(
            id: 'w_1',
            word: '认真',
            subject: 'chinese',
            memoryStage: 'learning',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('语言学习'), findsOneWidget);
    expect(find.text('语文'), findsWidgets);
    expect(find.text('英语'), findsWidgets);
    expect(find.text('词汇掌握'), findsOneWidget);
    expect(find.textContaining('已掌握'), findsWidgets);
    expect(find.text('43/60'), findsOneWidget);
    expect(find.text('72%'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('今日待复习'), findsOneWidget);
    expect(find.text('今日每日练习'), findsOneWidget);
    expect(find.text('约 10 分钟'), findsOneWidget);
    expect(find.text('闪卡复习'), findsOneWidget);
    expect(find.text('× 8 词'), findsOneWidget);
    expect(find.text('听写练习'), findsOneWidget);
    expect(find.text('× 4 词'), findsOneWidget);
    expect(find.text('发音评测'), findsOneWidget);
    expect(find.text('× 3 词'), findsOneWidget);
    expect(find.text('语境运用'), findsOneWidget);
    expect(find.text('× 2 词'), findsOneWidget);
    expect(find.text('开始今日练习'), findsOneWidget);
    expect(find.textContaining('完成后宠物'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('生词本 · 三上第一课'), findsOneWidget);
    expect(find.text('听力训练 ›'), findsOneWidget);
    expect(find.text('朗读背诵 ›'), findsOneWidget);
    expect(find.text('认真'), findsOneWidget);
    expect(find.text('rèn zhēn'), findsOneWidget);
    expect(find.text('做事专心，不马虎'), findsOneWidget);
    expect(find.text('背诵中'), findsOneWidget);
    expect(find.text('勇敢'), findsOneWidget);
    expect(find.text('新词'), findsOneWidget);
    expect(find.text('温暖'), findsOneWidget);
    expect(find.text('短期记忆'), findsOneWidget);
    expect(find.text('观察'), findsOneWidget);
    expect(find.text('巩固中'), findsOneWidget);
    expect(find.text('快乐'), findsOneWidget);
    expect(find.text('已掌握'), findsWidgets);
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('课程'), findsOneWidget);
  });
}
