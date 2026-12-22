import 'dart:async';

import '../models/stream_event.dart';
import 'ws_client.dart';

String lessonMasteryPathId(String textbookId) {
  if (textbookId.startsWith('k12-') || textbookId.startsWith('topic_')) {
    return textbookId;
  }
  return 'k12-$textbookId';
}

enum _TurnState { idle, running, waitingForReply }

class LessonSession {
  LessonSession({
    required this.client,
    required String textbookId,
    this.persona,
  }) : masteryPathId = lessonMasteryPathId(textbookId);

  final K12WsClient client;
  final String masteryPathId;
  final String? persona;

  StreamSubscription<TurnServerEvent>? _subscription;
  String? _sessionId;
  String? _turnId;
  _TurnState _state = _TurnState.idle;

  Future<void> start() async {
    _subscription ??= client.events.listen(_track);
    await client.connect();
    _startTurn('我们开始上课吧');
  }

  void send(String text) {
    final turnId = _turnId;
    if (turnId != null && _state == _TurnState.waitingForReply) {
      client.submitReply(turnId: turnId, text: text);
      _state = _TurnState.running;
      return;
    }
    if (turnId != null && _state == _TurnState.running) {
      client.sendUserInput(turnId: turnId, content: text);
      return;
    }
    _startTurn(text);
  }

  void answer(String questionId, String text) {
    _startTurn(text, masteryAnswer: {'question_id': questionId, 'text': text});
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
  }

  void _startTurn(String content, {Map<String, String>? masteryAnswer}) {
    client.startLesson(
      content: content,
      sessionId: _sessionId,
      masteryPathId: masteryPathId,
      masteryAnswer: masteryAnswer,
      persona: persona,
    );
    _state = _TurnState.running;
  }

  void _track(TurnServerEvent event) {
    if (event is! StreamEvent) {
      return;
    }
    if (event.sessionId.isNotEmpty) {
      _sessionId = event.sessionId;
    }
    if (event.turnId.isNotEmpty) {
      _turnId = event.turnId;
    }
    switch (event.type) {
      case 'wait_for_input':
        _state = _TurnState.waitingForReply;
      case 'done':
        _state = _TurnState.idle;
      default:
        if (_state == _TurnState.idle && event.turnId.isNotEmpty) {
          _state = _TurnState.running;
        }
    }
  }
}
