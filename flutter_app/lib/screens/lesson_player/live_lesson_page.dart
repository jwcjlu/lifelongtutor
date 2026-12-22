import 'dart:convert';

import 'package:flutter/material.dart';

import '../../models/stream_event.dart';
import '../../models/textbook.dart';
import '../../services/api_client.dart';
import '../../services/lesson_session.dart';
import '../../services/recorder_service.dart';
import '../../services/ws_client.dart';
import 'lesson_player_screen.dart';

class LiveLessonPage extends StatefulWidget {
  const LiveLessonPage({
    super.key,
    required this.textbookId,
    this.teacherName = '老师',
    this.lessonTitle = '本节课',
    this.personaId,
    this.skills = const [],
    this.client,
    this.apiClient,
    this.recorder,
  });

  final String textbookId;
  final String teacherName;
  final String lessonTitle;
  final String? personaId;

  /// Teaching-method skill ids (DeepTutor `teaching` skills) for this lesson.
  final List<String> skills;
  final K12WsClient? client;
  final K12ApiClient? apiClient;
  final RecorderService? recorder;

  @override
  State<LiveLessonPage> createState() => _LiveLessonPageState();
}

class _LiveLessonPageState extends State<LiveLessonPage> {
  late final K12WsClient _client;
  late final bool _ownsClient;
  late final LessonSession _session;
  late final K12ApiClient _api;
  String? _error;
  List<TextbookModule> _outline = const [];
  String _askHint = '';

  @override
  void initState() {
    super.initState();
    _ownsClient = widget.client == null;
    _client = widget.client ?? K12WsClient(url: K12WsClient.defaultUrl);
    _api = widget.apiClient ??
        K12ApiClient(baseUrl: K12ApiClient.defaultBaseUrl);
    _session = LessonSession(
      client: _client,
      textbookId: widget.textbookId,
      persona: widget.personaId,
      skills: widget.skills,
    );
    _client.events.listen(_onEvent);
    _start();
    _loadOutline();
    _loadAskHint();
  }

  void _onEvent(TurnServerEvent event) {
    // When a turn settles (done), refresh the outline and suggested question.
    if (event is StreamEvent && event.type == 'done') {
      _loadOutline();
      _loadAskHint();
    }
  }

  Future<void> _loadOutline() async {
    try {
      final detail = await _api.getTextbook(widget.textbookId);
      if (!mounted) {
        return;
      }
      setState(() => _outline = detail.modules);
    } catch (_) {
      // The outline is supplementary; the lesson still works without it.
    }
  }

  Future<void> _loadAskHint() async {
    try {
      final hint = await _api.getAskHint(widget.textbookId);
      if (!mounted) {
        return;
      }
      setState(() => _askHint = hint);
    } catch (_) {
      // A missing hint keeps the static placeholder.
    }
  }

  Future<void> _start() async {
    try {
      await _session.start();
    } catch (_) {
      if (mounted) {
        setState(() => _error = '课堂连接失败，请稍后再试。');
      }
    }
  }

  Future<String> _listen() async {
    final recorder = widget.recorder ?? RecorderService();
    final bytes = await recorder.record();
    return _api.transcribeSpeech(
      audioBase64: base64Encode(bytes),
      mimeType: 'audio/wav',
    );
  }

  @override
  void dispose() {
    _session.dispose();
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
      lessonTitle: widget.lessonTitle,
      events: _client.events,
      onSend: _session.send,
      onListen: _listen,
      onAnswer: _session.answer,
      outline: _outline,
      askHint: _askHint,
    );
  }
}
