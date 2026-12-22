import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/services/lesson_session.dart';
import 'package:k12_student/services/ws_client.dart';

class FakeTurnSocket implements TurnSocket {
  final _controller = StreamController<dynamic>.broadcast();
  final sent = <Map<String, dynamic>>[];

  @override
  Stream<dynamic> get messages => _controller.stream;

  @override
  void send(String data) {
    sent.add(jsonDecode(data) as Map<String, dynamic>);
  }

  @override
  Future<void> close() => _controller.close();

  void receive(Map<String, dynamic> event) {
    _controller.add(jsonEncode(event));
  }
}

Future<(LessonSession, FakeTurnSocket)> _open(String textbookId) async {
  final socket = FakeTurnSocket();
  final client = K12WsClient(
    url: Uri.parse('ws://test/ws'),
    socketFactory: () async => socket,
  );
  final session = LessonSession(client: client, textbookId: textbookId);
  await session.start();
  return (session, socket);
}

Map<String, dynamic> _event(String type, {String content = '', int seq = 1}) {
  return {
    'type': type,
    'content': content,
    'seq': seq,
    'turn_id': 'turn-1',
    'session_id': 'session-1',
  };
}

void main() {
  test('mastery path ids are used as-is and textbook ids get the k12 prefix', () {
    expect(lessonMasteryPathId('topic_b107'), 'topic_b107');
    expect(lessonMasteryPathId('k12-pep-chinese-g3-a'), 'k12-pep-chinese-g3-a');
    expect(lessonMasteryPathId('pep-math-g3-a'), 'k12-pep-math-g3-a');
  });

  test('opening a mastery topic starts the lesson on that exact path', () async {
    final (_, socket) = await _open('topic_b107');
    expect(socket.sent.single['type'], 'start_turn');
    expect(socket.sent.single['mastery_path_id'], 'topic_b107');
    expect(socket.sent.single['knowledge_bases'], isEmpty);
  });

  test('a reply while the teacher waits for input answers ask_user', () async {
    final (session, socket) = await _open('topic_b107');
    socket.receive(_event('wait_for_input', content: '你想学哪个呀？', seq: 9));
    await Future<void>.delayed(Duration.zero);

    session.send('是的');

    final reply = socket.sent.last;
    expect(reply['type'], 'submit_user_reply');
    expect(reply['turn_id'], 'turn-1');
    expect(reply['text'], '是的');
  });

  test('after a finished turn the next message continues the same session', () async {
    final (session, socket) = await _open('topic_b107');
    socket.receive(_event('content', content: '我们来学小数'));
    socket.receive(_event('done', seq: 2));
    await Future<void>.delayed(Duration.zero);

    session.send('好的');

    final next = socket.sent.last;
    expect(next['type'], 'start_turn');
    expect(next['session_id'], 'session-1');
    expect(next['mastery_path_id'], 'topic_b107');
    expect(next['content'], '好的');
  });

  test('a message during a running turn is injected as user_input', () async {
    final (session, socket) = await _open('topic_b107');
    socket.receive(_event('content', content: '我们来学小数'));
    await Future<void>.delayed(Duration.zero);

    session.send('等一下');

    expect(socket.sent.last['type'], 'user_input');
    expect(socket.sent.last['turn_id'], 'turn-1');
  });

  test('a late event from a finished turn does not resurrect running', () async {
    final (session, socket) = await _open('topic_b107');
    socket.receive(_event('content', content: '我们来学小数'));
    socket.receive(_event('done', seq: 2));
    // A buffered event for the same finished turn arrives after `done`.
    socket.receive(_event('progress', content: 'done', seq: 3));
    await Future<void>.delayed(Duration.zero);

    session.send('1拆成10份，其中的3份，0.2');

    final next = socket.sent.last;
    expect(next['type'], 'start_turn',
        reason: 'a finished turn must not turn the reply into user_input');
    expect(next['session_id'], 'session-1');
    expect(next['content'], '1拆成10份，其中的3份，0.2');
  });

  test('a rejected user_input ack drops back to idle', () async {
    final (session, socket) = await _open('topic_b107');
    socket.receive(_event('content', content: '我们来学小数'));
    await Future<void>.delayed(Duration.zero);

    session.send('在吗');
    expect(socket.sent.last['type'], 'user_input');

    socket.receive({
      'type': 'command_ack',
      'command_id': 'k12-cmd-1',
      'command_type': 'user_input',
      'accepted': false,
      'error_code': 'turn_not_active',
    });
    await Future<void>.delayed(Duration.zero);

    session.send('继续');
    expect(socket.sent.last['type'], 'start_turn');
  });
}
