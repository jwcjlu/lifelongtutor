import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/quiz_card.dart';
import 'package:k12_student/models/stream_event.dart';
import 'package:k12_student/screens/lesson_player/lesson_player_screen.dart';
import 'package:k12_student/services/ws_protocol.dart';

void main() {
  test('parses mastery_question card from tool_result metadata', () {
    final card = QuizCard.fromEvent(
      StreamEvent.fromJson({
        'type': 'tool_result',
        'content': '',
        'seq': 5,
        'turn_id': 'turn-1',
        'metadata': {
          'tool_metadata': {
            'mastery_question': {
              'question_id': 'q-1',
              'prompt': '秒针走一圈是多少秒？',
              'question_type': 'choice',
              'options': [
                {'label': 'A', 'body': '12 秒'},
                {'label': 'B', 'body': '60 秒'},
              ],
            },
          },
        },
      }),
    );

    expect(card, isNotNull);
    expect(card!.questionId, 'q-1');
    expect(card.prompt, '秒针走一圈是多少秒？');
    expect(card.options.map((o) => o.label), ['A', 'B']);
  });

  test('start_turn can carry mastery_answer for a quiz card', () {
    final payload = buildStartTurn(
      content: 'B',
      masteryPathId: 'k12-pep-math-g3-a',
      masteryAnswer: {'question_id': 'q-1', 'text': 'B'},
    );
    expect(payload['mastery_answer'], {'question_id': 'q-1', 'text': 'B'});
    expect(payload['content'], 'B');
  });

  testWidgets('lesson player shows quiz options and submits the chosen answer',
      (tester) async {
    final events = StreamController<TurnServerEvent>();
    String? answeredId;
    String? answeredText;

    await tester.pumpWidget(
      MaterialApp(
        home: LessonPlayerScreen(
          teacherName: '王老师',
          events: events.stream,
          onSend: (_) {},
          onAnswer: (questionId, text) {
            answeredId = questionId;
            answeredText = text;
          },
        ),
      ),
    );

    events.add(
      StreamEvent.fromJson({
        'type': 'tool_result',
        'content': '',
        'seq': 5,
        'turn_id': 'turn-1',
        'metadata': {
          'tool_metadata': {
            'mastery_question': {
              'question_id': 'q-1',
              'prompt': '秒针走一圈是多少秒？',
              'question_type': 'choice',
              'options': [
                {'label': 'A', 'body': '12 秒'},
                {'label': 'B', 'body': '60 秒'},
              ],
            },
          },
        },
      }),
    );
    await tester.pump();

    expect(find.text('秒针走一圈是多少秒？'), findsOneWidget);
    await tester.tap(find.text('B. 60 秒'));
    await tester.pump();

    expect(answeredId, 'q-1');
    expect(answeredText, 'B');

    await events.close();
  });
}
