import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/quiz_card.dart';
import '../../models/stream_event.dart';
import '../../widgets/teacher_markdown.dart';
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
  final _scroll = ScrollController();
  final _messages = <ChatMessage>[];
  StreamSubscription<TurnServerEvent>? _subscription;
  String _status = '正在上课…';
  QuizCard? _quiz;
  QuizCard? _lastQuiz;
  String? _selectedLabel;
  GradeResult? _grade;
  bool _startNewTeacherBubble = false;

  @override
  void initState() {
    super.initState();
    _subscription = widget.events.listen(_onEvent);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) {
        return;
      }
      final position = _scroll.position;
      if (position.maxScrollExtent - position.pixels < 240) {
        _scroll.jumpTo(position.maxScrollExtent);
      }
    });
  }

  void _onEvent(TurnServerEvent event) {
    if (event is StreamEvent && event.type == 'content' && event.content.isNotEmpty) {
      setState(() {
        final continues = _messages.isNotEmpty &&
            _messages.last.fromTeacher &&
            !_startNewTeacherBubble;
        if (continues) {
          final last = _messages.removeLast();
          _messages.add(ChatMessage(fromTeacher: true, text: '${last.text}${event.content}'));
        } else {
          _messages.add(ChatMessage(fromTeacher: true, text: event.content.trimLeft()));
        }
        _startNewTeacherBubble = false;
        if (_status == '老师正在想…') {
          _status = '正在讲解中…';
        }
      });
      _scrollToEnd();
      return;
    }
    if (event is StreamEvent && event.type == 'tool_call') {
      _startNewTeacherBubble = true;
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
    if (event is StreamEvent && event.type == 'wait_for_input') {
      setState(() => _status = '老师在等你回答');
    }
    if (event is StreamEvent && event.type == 'error') {
      setState(() => _status = '出了点小问题：${event.content}');
    }
    if (event is StreamEvent && event.type == 'done' && !_status.startsWith('出了点小问题')) {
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

  static const _ink = Color(0xFF2E2A26);
  static const _muted = Color(0xFF7A726A);
  static const _faint = Color(0xFFA89F95);
  static const _blue = Color(0xFF3F7DF6);

  @override
  Widget build(BuildContext context) {
    final unitLine = widget.unitLabel.isEmpty
        ? widget.teacherName
        : '${widget.unitLabel} · ${widget.teacherName}';
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              children: [
                _header(unitLine),
                _teacherBar(),
                Expanded(child: _conversation()),
                if (_quiz != null) _quizCard(_quiz!),
                if (_grade != null && _grade!.explanation.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Text(_grade!.explanation),
                  ),
                _composer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(String unitLine) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 12, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: _ink),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.lessonTitle,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                Text(
                  '$unitLine · 本节进度 · $_status',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: _faint),
                ),
              ],
            ),
          ),
          const Icon(Icons.volume_up_outlined, color: _blue),
        ],
      ),
    );
  }

  Widget _teacherBar() {
    final headline = switch (_status) {
      '老师在等你回答' => '轮到你啦',
      '这节课先到这里' => '讲完这一段啦，有问题随时问',
      _ => '正在讲解中…',
    };
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFFD6E6FF),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text('👩‍🏫', style: TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      widget.teacherName,
                      style: const TextStyle(
                        color: _blue,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      headline,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                const Text(
                  '白板 · 跟着老师一起看，重点会加粗显示',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: _muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _conversation() {
    if (_messages.isEmpty) {
      return const Center(
        child: Text(
          '老师正在备课，马上开始…',
          style: TextStyle(color: _muted),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final bubbleWidth = constraints.maxWidth * 0.86;
        return ListView.builder(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          itemCount: _messages.length,
          itemBuilder: (context, index) {
            final message = _messages[index];
            return _bubble(message, bubbleWidth);
          },
        );
      },
    );
  }

  Widget _bubble(ChatMessage message, double maxWidth) {
    const body = TextStyle(fontSize: 16, height: 1.65, color: _ink);
    if (!message.fromTeacher) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12, left: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          constraints: BoxConstraints(maxWidth: maxWidth),
          decoration: const BoxDecoration(
            color: _blue,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(4),
            ),
          ),
          child: Text(
            message.text,
            style: body.copyWith(color: Colors.white),
          ),
        ),
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        constraints: BoxConstraints(maxWidth: maxWidth),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(4),
            topRight: Radius.circular(18),
            bottomLeft: Radius.circular(18),
            bottomRight: Radius.circular(18),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: TeacherMarkdown(message.text, style: body),
      ),
    );
  }

  Widget _quizCard(QuizCard quiz) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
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
            const Text(
              '小测验 · 选择题',
              style: TextStyle(
                color: Color(0xFFE08E12),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              quiz.prompt,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            ...quiz.options.map(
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
    );
  }

  Widget _composer() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              SizedBox(
                height: 44,
                child: FilledButton.icon(
                  onPressed: widget.onListen == null ? () => _send() : _listen,
                  icon: const Icon(Icons.mic, size: 20),
                  label: const Text(
                    '按住说话',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7A66),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _controller,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  decoration: InputDecoration(
                    hintText: '跟老师说…',
                    isDense: true,
                    filled: true,
                    fillColor: const Color(0xFFF6F2EC),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 44,
                child: FilledButton(
                  onPressed: () => _send(),
                  style: FilledButton.styleFrom(
                    backgroundColor: _blue,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: const Text(
                    '发送',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              '也可以打字提问哦',
              style: TextStyle(fontSize: 11, color: _faint),
            ),
          ),
        ],
      ),
    );
  }
}

