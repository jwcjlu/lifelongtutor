import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/stream_event.dart';

void main() {
  test('parses a v2 content stream event', () {
    final event = TurnServerEvent.parse({
      'type': 'content',
      'source': 'k12_lesson',
      'stage': 'responding',
      'content': '我们先认识秒。',
      'metadata': {'safe': true},
      'session_id': 'session-1',
      'turn_id': 'turn-1',
      'seq': 3,
      'timestamp': 12.5,
      'protocol_version': '2.0',
    });

    expect(event, isA<StreamEvent>());
    final stream = event as StreamEvent;
    expect(stream.type, 'content');
    expect(stream.content, '我们先认识秒。');
    expect(stream.seq, 3);
    expect(stream.turnId, 'turn-1');
    expect(stream.metadata['safe'], true);
  });

  test('parses protocol_error and pong events', () {
    final error = TurnServerEvent.parse({
      'type': 'protocol_error',
      'error_code': 'invalid_command',
      'message': 'Command does not match the turn protocol.',
      'retryable': false,
      'session_id': '',
      'turn_id': '',
      'protocol_version': '2.0',
    });
    expect(error, isA<ProtocolErrorEvent>());
    expect((error as ProtocolErrorEvent).errorCode, 'invalid_command');

    final pong = TurnServerEvent.parse({
      'type': 'pong',
      'protocol_version': '2.0',
    });
    expect(pong, isA<PongEvent>());
  });
}
