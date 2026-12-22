import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/stream_event.dart';
import 'package:k12_student/models/textbook.dart';
import 'package:k12_student/screens/lesson_player/lesson_player_screen.dart';
import 'package:k12_student/widgets/teacher_markdown.dart';

void main() {
  testWidgets('lesson player appends streamed teacher content and sends replies',
      (tester) async {
    final events = StreamController<TurnServerEvent>();
    final sent = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: LessonPlayerScreen(
          teacherName: '王老师',
          events: events.stream,
          onSend: sent.add,
        ),
      ),
    );

    events.add(
      const StreamEvent(
        type: 'content',
        content: '我们先认识秒。',
        seq: 1,
        turnId: 'turn-1',
      ),
    );
    await tester.pump();

    expect(find.text('王老师'), findsWidgets);
    expect(find.text('我们先认识秒。'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '秒针走一圈是多少秒？');
    await tester.tap(find.text('发送'));
    await tester.pump();

    expect(sent, ['秒针走一圈是多少秒？']);
    expect(find.text('秒针走一圈是多少秒？'), findsOneWidget);

    await events.close();
  });

  testWidgets('lesson player can send a spoken reply from voice input',
      (tester) async {
    final events = StreamController<TurnServerEvent>();
    final sent = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: LessonPlayerScreen(
          teacherName: '王老师',
          events: events.stream,
          onSend: sent.add,
          onListen: () async => '我想继续学时间换算',
        ),
      ),
    );

    await tester.tap(find.text('按住说话'));
    await tester.pumpAndSettle();
    expect(sent, ['我想继续学时间换算']);
    expect(find.text('我想继续学时间换算'), findsOneWidget);

    await events.close();
  });

  testWidgets('teacher markdown renders as formatted text without symbols',
      (tester) async {
    final events = StreamController<TurnServerEvent>();
    await tester.pumpWidget(
      MaterialApp(
        home: LessonPlayerScreen(
          teacherName: '王老师',
          events: events.stream,
          onSend: (_) {},
        ),
      ),
    );

    events.add(
      const StreamEvent(
        type: 'content',
        content: '今天学**小数**\n## 一、小数是什么\n```\n0.1\n```\n---\n- 满十进一',
        seq: 1,
        turnId: 'turn-1',
      ),
    );
    await tester.pump();

    expect(find.textContaining('今天学', findRichText: true), findsOneWidget);
    expect(find.textContaining('一、小数是什么', findRichText: true), findsOneWidget);
    expect(find.textContaining('满十进一', findRichText: true), findsOneWidget);
    expect(find.byType(AlignedCodeBlock), findsOneWidget);
    expect(find.textContaining('**', findRichText: true), findsNothing);
    expect(find.textContaining('##', findRichText: true), findsNothing);
    expect(find.textContaining('```', findRichText: true), findsNothing);

    await events.close();
  });

  testWidgets('code blocks keep Chinese and ASCII columns aligned', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AlignedCodeBlock(code: '  5.36\n+ 1.52\n整数部'),
        ),
      ),
    );

    final rows = find.descendant(
      of: find.byType(AlignedCodeBlock),
      matching: find.byType(Row),
    );
    final widths = [
      for (var i = 0; i < 3; i++) tester.getSize(rows.at(i)).width,
    ];
    expect(widths[1], closeTo(widths[0], 0.01));
    expect(widths[2], closeTo(widths[0], 0.01));
    expect(isWideCodePoint('整'.runes.first), isTrue);
    expect(isWideCodePoint('↑'.runes.first), isFalse);
  });

  testWidgets('teacher markdown renders fractions, math symbols, and blockquotes',
      (tester) async {
    final events = StreamController<TurnServerEvent>();
    await tester.pumpWidget(
      MaterialApp(
        home: LessonPlayerScreen(
          teacherName: '李老师',
          events: events.stream,
          onSend: (_) {},
        ),
      ),
    );

    events.add(
      const StreamEvent(
        type: 'content',
        content: r'> **1 角钱**就是 1 元的 $\frac{1}{10}$，写成小数就是 **0.1 元**'
            '\n'
            r'- $3 \times 4 \div 2 = 6$',
        seq: 1,
        turnId: 'turn-1',
      ),
    );
    await tester.pump();

    expect(find.textContaining(r'\frac', findRichText: true), findsNothing);
    expect(find.textContaining(r'$', findRichText: true), findsNothing);
    expect(find.textContaining('> ', findRichText: true), findsNothing);
    expect(find.textContaining('角钱', findRichText: true), findsOneWidget);

    await events.close();
  });

  testWidgets('teacher narration around a tool call becomes separate bubbles',
      (tester) async {
    final events = StreamController<TurnServerEvent>();
    await tester.pumpWidget(
      MaterialApp(
        home: LessonPlayerScreen(
          teacherName: '王老师',
          events: events.stream,
          onSend: (_) {},
        ),
      ),
    );

    events
      ..add(const StreamEvent(type: 'content', content: '让我先备课', seq: 1))
      ..add(const StreamEvent(type: 'tool_call', content: 'rag', seq: 2))
      ..add(const StreamEvent(type: 'content', content: '好的，开始上课', seq: 3));
    await tester.pump();
    await tester.pump();

    expect(find.text('让我先备课'), findsOneWidget);
    expect(find.text('好的，开始上课'), findsOneWidget);

    await events.close();
  });

  testWidgets('lesson player tells the student when the teacher waits or fails',
      (tester) async {
    final events = StreamController<TurnServerEvent>();
    await tester.pumpWidget(
      MaterialApp(
        home: LessonPlayerScreen(
          teacherName: '王老师',
          events: events.stream,
          onSend: (_) {},
        ),
      ),
    );

    events.add(
      const StreamEvent(
        type: 'wait_for_input',
        content: '你想学哪个呀？',
        seq: 2,
        turnId: 'turn-1',
      ),
    );
    await tester.pump();
    expect(find.textContaining('老师在等你回答'), findsOneWidget);

    events.add(
      const StreamEvent(
        type: 'error',
        content: '请求的操作未完成，请重试。',
        seq: 3,
        turnId: 'turn-1',
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('请求的操作未完成，请重试。'), findsOneWidget);

    await events.close();
  });

  testWidgets('lesson player matches prototype classroom chrome', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final events = StreamController<TurnServerEvent>();
    await tester.pumpWidget(
      MaterialApp(
        home: LessonPlayerScreen(
          teacherName: '李老师',
          lessonTitle: '万以内的进位加法',
          unitLabel: '第二单元',
          events: events.stream,
          onSend: (_) {},
          onListen: () async => '我想提问',
        ),
      ),
    );

    expect(find.text('万以内的进位加法'), findsOneWidget);
    expect(find.textContaining('第二单元'), findsOneWidget);
    expect(find.text('李老师'), findsWidgets);
    expect(find.text('正在讲解中…'), findsOneWidget);
    expect(find.textContaining('本节进度'), findsOneWidget);
    expect(find.textContaining('白板'), findsOneWidget);
    expect(find.text('按住说话'), findsOneWidget);
    expect(find.text('也可以打字提问哦'), findsOneWidget);

    await events.close();
  });

  testWidgets('lesson player shows the ask hint as the composer placeholder',
      (tester) async {
    final events = StreamController<TurnServerEvent>();
    await tester.pumpWidget(
      MaterialApp(
        home: LessonPlayerScreen(
          teacherName: '李老师',
          events: events.stream,
          onSend: (_) {},
          askHint: '小数点和整数部分有什么不同？',
        ),
      ),
    );
    expect(find.text('小数点和整数部分有什么不同？'), findsOneWidget);
    await events.close();
  });

  testWidgets('lesson player shows the outline with status and mastery ring',
      (tester) async {
    final events = StreamController<TurnServerEvent>();
    await tester.pumpWidget(
      MaterialApp(
        home: LessonPlayerScreen(
          teacherName: '李老师',
          events: events.stream,
          onSend: (_) {},
          outline: const [
            TextbookModule(
              id: 'm1',
              name: '小数运算',
              order: 1,
              knowledgePoints: [
                KnowledgePointSummary(
                    id: 'k1', name: '小数的意义', status: 'mastered'),
                KnowledgePointSummary(
                    id: 'k2', name: '小数加减法', status: 'new'),
              ],
            ),
          ],
        ),
      ),
    );
    expect(find.text('大纲'), findsOneWidget);
    // Module counter + panel counter both show 1/2
    expect(find.text('1/2'), findsNWidgets(2));
    expect(find.text('小数的意义'), findsOneWidget);
    expect(find.text('小数加减法'), findsOneWidget);
    expect(find.text('下一个'), findsOneWidget); // current point badge
    await events.close();
  });
}
