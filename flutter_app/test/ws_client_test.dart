import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/stream_event.dart';
import 'package:k12_student/services/ws_client.dart';
import 'package:k12_student/services/ws_protocol.dart';

class FakeTurnSocket implements TurnSocket {
  final _controller = StreamController<dynamic>.broadcast();
  final sent = <Map<String, dynamic>>[];
  bool closed = false;

  @override
  Stream<dynamic> get messages => _controller.stream;

  @override
  void send(String data) {
    sent.add(jsonDecode(data) as Map<String, dynamic>);
  }

  @override
  Future<void> close() async {
    closed = true;
    await _controller.close();
  }

  void receive(Map<String, dynamic> event) {
    _controller.add(jsonEncode(event));
  }
}

void main() {
  test('start_turn uses protocol 2.0 content field and k12_lesson', () {
    final payload = buildStartTurn(
      content: '我们继续上数学课吧',
      sessionId: 'session-1',
      masteryPathId: 'k12-pep-math-g3-a',
      persona: 'warm-coach',
    );

    expect(payload['type'], 'start_turn');
    expect(payload['protocol_version'], '2.0');
    expect(payload['content'], '我们继续上数学课吧');
    expect(payload['capability'], 'k12_lesson');
    expect(payload['session_id'], 'session-1');
    expect(payload['mastery_path_id'], 'k12-pep-math-g3-a');
    expect(payload['persona'], 'warm-coach');
    expect(payload.containsKey('message'), isFalse);
    expect(payload.containsKey('grade'), isFalse);
  });

  test('client sends start_turn and emits streamed content then done', () async {
    final socket = FakeTurnSocket();
    final client = K12WsClient(
      url: Uri.parse('ws://127.0.0.1:8001/ws'),
      socketFactory: () async => socket,
    );
    final received = <TurnServerEvent>[];
    final sub = client.events.listen(received.add);

    await client.connect();
    client.startLesson(
      content: '我们继续上数学课吧',
      sessionId: 'session-1',
      masteryPathId: 'k12-pep-math-g3-a',
    );

    expect(socket.sent, hasLength(1));
    expect(socket.sent.single['type'], 'start_turn');
    expect(socket.sent.single['protocol_version'], '2.0');

    socket.receive({
      'type': 'content',
      'content': '你好',
      'session_id': 'session-1',
      'turn_id': 'turn-1',
      'seq': 1,
      'timestamp': 1,
      'protocol_version': '2.0',
      'metadata': {},
    });
    socket.receive({
      'type': 'done',
      'content': '',
      'session_id': 'session-1',
      'turn_id': 'turn-1',
      'seq': 2,
      'timestamp': 2,
      'protocol_version': '2.0',
      'metadata': {},
    });
    await Future<void>.delayed(Duration.zero);

    expect(received.whereType<StreamEvent>().map((e) => e.type), ['content', 'done']);
    expect(client.lastSeqFor('turn-1'), 2);

    await sub.cancel();
    await client.close();
  });

  test('reconnect resumes from the last seen seq', () async {
    final first = FakeTurnSocket();
    final second = FakeTurnSocket();
    var sockets = 0;
    final client = K12WsClient(
      url: Uri.parse('ws://127.0.0.1:8001/ws'),
      socketFactory: () async => sockets++ == 0 ? first : second,
    );

    await client.connect();
    client.startLesson(content: '继续', sessionId: 'session-1');
    first.receive({
      'type': 'content',
      'content': '第一句',
      'session_id': 'session-1',
      'turn_id': 'turn-9',
      'seq': 4,
      'timestamp': 1,
      'protocol_version': '2.0',
      'metadata': {},
    });
    await Future<void>.delayed(Duration.zero);

    await client.reconnect();

    expect(second.sent, isNotEmpty);
    expect(second.sent.first['type'], 'resume_from');
    expect(second.sent.first['turn_id'], 'turn-9');
    expect(second.sent.first['seq'], 4);
    expect(second.sent.first['protocol_version'], '2.0');

    await client.close();
  });
}
