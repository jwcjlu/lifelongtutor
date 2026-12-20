import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/stream_event.dart';
import 'package:k12_student/screens/lesson_player/lesson_player_screen.dart';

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
}
