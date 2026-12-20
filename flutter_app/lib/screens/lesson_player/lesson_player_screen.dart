import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/quiz_card.dart';
import '../../models/stream_event.dart';
import 'quiz_feedback_screen.dart';

class ChatMessage {
  const ChatMessage({required this.fromTeacher, required this.text});

  final bool fromTeacher;
  final String text;
}

class LessonPlayerScreen extends StatefulWidget {
  const LessonPlayerScreen({
    super.key,
    required this.teacherName,
    required this.events,
    required this.onSend,
    this.onAnswer,
    this.onListen,
    this.lessonTitle = '本节课',
    this.unitLabel = '',
  });

  final String teacherName;
  final Stream<TurnServerEvent> events;
  final ValueChanged<String> onSend;
  final void Function(String questionId, String text)? onAnswer;
  final Future<String> Function()? onListen;
  final String lessonTitle;
  final String unitLabel;

  @override
  State<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends State<LessonPlayerScreen> {
  final _controller = TextEditingController();
  final _messages = <ChatMessage>[];
  StreamSubscription<TurnServerEvent>? _subscription;
  String _status = '正在上课…';
  QuizCard? _quiz;
  QuizCard? _lastQuiz;
  String? _selectedLabel;
  GradeResult? _grade;

  @override
  void initState() {
    super.initState();
    _subscription = widget.events.listen(_onEvent);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onEvent(TurnServerEvent event) {
    if (event is StreamEvent && event.type == 'content' && event.content.isNotEmpty) {
      setState(() {
        if (_messages.isNotEmpty && _messages.last.fromTeacher) {
          final last = _messages.removeLast();
          _messages.add(ChatMessage(fromTeacher: true, text: '${last.text}${event.content}'));
        } else {
          _messages.add(ChatMessage(fromTeacher: true, text: event.content));
        }
      });
      return;
    }
    if (event is StreamEvent) {
      final card = QuizCard.fromEvent(event);
      if (card != null) {
        setState(() {
          _quiz = card;
          _grade = null;
          _status = '请选出你的答案';
        });
        return;
      }
      final grade = GradeResult.fromEvent(event);
      if (grade != null) {
        setState(() {
          _grade = grade;
          _quiz = null;
          _status = grade.isCorrect == true ? '答对了！' : '再想一想';
        });
        final quiz = _lastQuiz;
        final selected = _selectedLabel;
        if (quiz != null && selected != null && mounted) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => QuizFeedbackScreen(
                quiz: quiz,
                selectedLabel: selected,
                grade: grade,
              ),
            ),
          );
        }
        return;
      }
    }
    if (event is StreamEvent && event.type == 'done') {
      setState(() => _status = '这节课先到这里');
    }
    if (event is ProtocolErrorEvent) {
      setState(() => _status = event.message);
    }
  }

  void _answer(String text) {
    final quiz = _quiz;
    if (quiz == null) {
      return;
    }
    widget.onAnswer?.call(quiz.questionId, text);
    setState(() {
      _messages.add(ChatMessage(fromTeacher: false, text: text));
      _lastQuiz = quiz;
      _selectedLabel = text;
      _quiz = null;
      _status = '老师正在批改…';
    });
  }

  void _send([String? spoken]) {
    final text = (spoken ?? _controller.text).trim();
    if (text.isEmpty) {
      return;
    }
    widget.onSend(text);
    setState(() {
      _messages.add(ChatMessage(fromTeacher: false, text: text));
      _controller.clear();
      _status = '老师正在想…';
    });
  }

  Future<void> _listen() async {
    final listen = widget.onListen;
    if (listen == null) {
      return;
    }
    final text = await listen();
    if (!mounted) {
      return;
    }
    _send(text);
  }

  @override
  Widget build(BuildContext context) {
    final unitLine = widget.unitLabel.isEmpty
        ? widget.teacherName
        : '${widget.unitLabel} · ${widget.teacherName}';
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    style: IconButton.styleFrom(backgroundColor: Colors.white),
                    icon: const Icon(Icons.arrow_back, color: Color(0xFF2E2A26)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.lessonTitle,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2E2A26),
                          ),
                        ),
                        Text(
                          unitLine,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF7A726A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.volume_up, color: Color(0xFF3F7DF6)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: const LinearProgressIndicator(
                      value: 0.6,
                      minHeight: 5,
                      backgroundColor: Color(0xFFF3ECE3),
                      color: Color(0xFFFFB23F),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '本节进度 第 3 / 5 步 · $_status',
                    style: const TextStyle(fontSize: 11, color: Color(0xFFA89F95)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFEAF2FF), Color(0xFFE3EEFF)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: const BoxDecoration(
                            color: Color(0xFFD6E6FF),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Text('👩‍🏫', style: TextStyle(fontSize: 36)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.teacherName,
                                style: const TextStyle(
                                  color: Color(0xFF3F7DF6),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                '正在讲解中…',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 16, color: Color(0xFF7A726A)),
                      SizedBox(width: 6),
                      Text(
                        '白板 · 跟着老师一起看',
                        style: TextStyle(color: Color(0xFF7A726A), fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Text(
                      '老师会把关键步骤写在这里。',
                      style: TextStyle(color: Color(0xFF5D5853), height: 1.6),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._messages.map((message) {
                    return Align(
                      alignment: message.fromTeacher
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        constraints: const BoxConstraints(maxWidth: 320),
                        decoration: BoxDecoration(
                          color: message.fromTeacher
                              ? Colors.white
                              : const Color(0xFFEAF2FF),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          message.text,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            if (_quiz != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 9, 14, 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFFFB23F), width: 2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '小测验 · 选择题',
                          style: TextStyle(
                            color: Color(0xFFE08E12),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _quiz!.prompt,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ..._quiz!.options.map(
                        (option) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: OutlinedButton(
                            onPressed: () => _answer(option.label),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text('${option.label}. ${option.body}'),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (_grade != null && _grade!.explanation.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(_grade!.explanation),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: '跟老师说…',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (_) => _send(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3ECE3),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.edit, color: Color(0xFF7A726A)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed: widget.onListen == null ? () => _send() : _listen,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFF7A66),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(27),
                          ),
                        ),
                        child: const Text(
                          '按住说话',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  TextButton(
                    onPressed: () => _send(),
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFFEAF2FF),
                      minimumSize: const Size(48, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      '发送',
                      style: TextStyle(
                        color: Color(0xFF3F7DF6),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                '也可以打字提问哦',
                style: TextStyle(fontSize: 11, color: Color(0xFFA89F95)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
