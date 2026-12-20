import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import '../../models/stream_event.dart';
import '../../services/api_client.dart';
import '../../services/recorder_service.dart';
import '../../services/ws_client.dart';
import 'lesson_player_screen.dart';

class LiveLessonPage extends StatefulWidget {
  const LiveLessonPage({
    super.key,
    required this.textbookId,
    this.teacherName = '老师',
    this.personaId,
    this.client,
    this.apiClient,
    this.recorder,
  });

  final String textbookId;
  final String teacherName;
  final String? personaId;
  final K12WsClient? client;
  final K12ApiClient? apiClient;
  final RecorderService? recorder;

  @override
  State<LiveLessonPage> createState() => _LiveLessonPageState();
}

class _LiveLessonPageState extends State<LiveLessonPage> {
  late final K12WsClient _client;
  late final bool _ownsClient;
  String? _turnId;
  bool _turnDone = true;
  String? _error;
  StreamSubscription<TurnServerEvent>? _subscription;

  @override
  void initState() {
    super.initState();
    _ownsClient = widget.client == null;
    _client = widget.client ?? K12WsClient(url: K12WsClient.defaultUrl);
    _subscription = _client.events.listen((event) {
      if (event is StreamEvent && event.turnId.isNotEmpty) {
        _turnId = event.turnId;
        _turnDone = event.type == 'done';
      }
    });
    _start();
  }

  Future<void> _start() async {
    try {
      await _client.connect();
      _client.startLesson(
        content: '我们开始上课吧',
        masteryPathId: 'k12-${widget.textbookId}',
        persona: widget.personaId,
      );
      _turnDone = false;
    } catch (_) {
      if (mounted) {
        setState(() => _error = '课堂连接失败，请稍后再试。');
      }
    }
  }

  Future<String> _listen() async {
    final recorder = widget.recorder ?? RecorderService();
    final api = widget.apiClient ?? K12ApiClient(baseUrl: K12ApiClient.defaultBaseUrl);
    final bytes = await recorder.record();
    return api.transcribeSpeech(
      audioBase64: base64Encode(bytes),
      mimeType: 'audio/wav',
    );
  }

  void _send(String text) {
    final turnId = _turnId;
    if (turnId != null && !_turnDone) {
      _client.sendUserInput(turnId: turnId, content: text);
      return;
    }
    _client.startLesson(
      content: text,
      masteryPathId: 'k12-${widget.textbookId}',
      persona: widget.personaId,
    );
    _turnDone = false;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    if (_ownsClient) {
      _client.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.teacherName)),
        body: Center(child: Text(_error!)),
      );
    }
    return LessonPlayerScreen(
      teacherName: widget.teacherName,
      events: _client.events,
      onSend: _send,
      onListen: _listen,
      onAnswer: (questionId, text) {
        _client.startLesson(
          content: text,
          masteryPathId: 'k12-${widget.textbookId}',
          masteryAnswer: {'question_id': questionId, 'text': text},
          persona: widget.personaId,
        );
        _turnDone = false;
      },
    );
  }
}
