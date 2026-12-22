import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../models/stream_event.dart';
import 'ws_protocol.dart';

abstract class TurnSocket {
  Stream<dynamic> get messages;
  void send(String data);
  Future<void> close();
}

class ChannelTurnSocket implements TurnSocket {
  ChannelTurnSocket(this._channel);

  final WebSocketChannel _channel;

  @override
  Stream<dynamic> get messages => _channel.stream;

  @override
  void send(String data) => _channel.sink.add(data);

  @override
  Future<void> close() => _channel.sink.close();
}

typedef TurnSocketFactory = Future<TurnSocket> Function();

class K12WsClient {
  K12WsClient({
    required this.url,
    TurnSocketFactory? socketFactory,
  }) : _socketFactory = socketFactory ?? (() => _connectChannel(url));

  final Uri url;
  final TurnSocketFactory _socketFactory;
  final _events = StreamController<TurnServerEvent>.broadcast();
  final _lastSeqByTurn = <String, int>{};

  TurnSocket? _socket;
  StreamSubscription<dynamic>? _subscription;
  String? _activeTurnId;
  int _commandSeq = 0;

  Stream<TurnServerEvent> get events => _events.stream;

  static final Uri defaultUrl = Uri.parse('ws://127.0.0.1:8001/ws');

  int lastSeqFor(String turnId) => _lastSeqByTurn[turnId] ?? 0;

  Future<void> connect() async {
    await _subscription?.cancel();
    _socket = await _socketFactory();
    _subscription = _socket!.messages.listen(
      _onMessage,
      onError: _events.addError,
    );
  }

  Future<void> reconnect() async {
    await _subscription?.cancel();
    await _socket?.close();
    await connect();
    final turnId = _activeTurnId;
    if (turnId != null && turnId.isNotEmpty) {
      _send(buildResumeFrom(turnId: turnId, seq: lastSeqFor(turnId)));
    }
  }

  void startLesson({
    required String content,
    String? sessionId,
    String? masteryPathId,
    String? persona,
    List<Map<String, dynamic>> attachments = const [],
    Map<String, String>? masteryAnswer,
    List<String> skills = const [],
  }) {
    _send(
      buildStartTurn(
        content: content,
        sessionId: sessionId,
        masteryPathId: masteryPathId,
        persona: persona,
        attachments: attachments,
        masteryAnswer: masteryAnswer,
        skills: skills,
      ),
    );
  }

  void ping() => _send(buildPing());

  void submitReply({
    required String turnId,
    String? text,
    List<Map<String, String>>? answers,
  }) {
    _send(
      buildSubmitUserReply(
        turnId: turnId,
        commandId: _nextCommandId(),
        text: text,
        answers: answers,
      ),
    );
  }

  void sendUserInput({required String turnId, required String content}) {
    _send(
      buildUserInput(
        turnId: turnId,
        content: content,
        commandId: _nextCommandId(),
      ),
    );
  }

  void cancelTurn(String turnId) {
    _send(buildCancelTurn(turnId: turnId, commandId: _nextCommandId()));
  }

  Future<void> close() async {
    await _subscription?.cancel();
    await _socket?.close();
    await _events.close();
  }

  void _onMessage(dynamic raw) {
    final decoded = raw is String ? jsonDecode(raw) : raw;
    if (decoded is! Map) {
      return;
    }
    final event = TurnServerEvent.parse(Map<String, dynamic>.from(decoded));
    if (event is StreamEvent && event.turnId.isNotEmpty) {
      _activeTurnId = event.turnId;
      final previous = _lastSeqByTurn[event.turnId] ?? 0;
      if (event.seq > previous) {
        _lastSeqByTurn[event.turnId] = event.seq;
      }
    }
    if (!_events.isClosed) {
      _events.add(event);
    }
  }

  void _send(Map<String, dynamic> payload) {
    final socket = _socket;
    if (socket == null) {
      throw StateError('WebSocket is not connected');
    }
    socket.send(jsonEncode(payload));
  }

  String _nextCommandId() {
    _commandSeq += 1;
    return 'k12-cmd-$_commandSeq';
  }
}

Future<TurnSocket> _connectChannel(Uri url) async {
  final channel = WebSocketChannel.connect(url);
  await channel.ready;
  return ChannelTurnSocket(channel);
}
