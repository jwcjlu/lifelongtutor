import 'package:flutter/material.dart';

import '../../models/error_lecture.dart';
import '../../models/variant_grade.dart';

typedef LectureLoader = Future<ErrorLecture> Function();
typedef VariantSubmitter = Future<VariantGradeResult> Function(String answer);
typedef LectureSpeaker = Future<void> Function(String text);

class ErrorLectureScreen extends StatefulWidget {
  const ErrorLectureScreen({
    super.key,
    required this.loadLecture,
    this.submitVariant,
    this.speakLecture,
  });

  final LectureLoader loadLecture;
  final VariantSubmitter? submitVariant;
  final LectureSpeaker? speakLecture;

  @override
  State<ErrorLectureScreen> createState() => _ErrorLectureScreenState();
}

class _ErrorLectureScreenState extends State<ErrorLectureScreen> {
  late Future<ErrorLecture> _future;
  final TextEditingController _answerController = TextEditingController();
  String? _resultLabel;
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    _future = widget.loadLecture();
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  String _stepTitle(ErrorLectureStep step) {
    switch (step.stepType) {
      case 'error_location':
        return '第${step.order}步 · 定位错误';
      case 'knowledge_recall':
        return '第${step.order}步 · 回顾知识点';
      case 'context_expand':
        return '第${step.order}步 · 回到原文';
      case 'principle_explain':
        return '第${step.order}步 · 原理解析';
      case 'worked_example':
        return '第${step.order}步 · 正确示范';
      case 'variant_practice':
        return '第${step.order}步 · 变式练习';
      case 'common_pitfall':
        return '第${step.order}步 · 常见误区';
      case 'self_check_hint':
        return '第${step.order}步 · 自查提示';
      default:
        return '第${step.order}步';
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'reviewing':
        return '复习中';
      case 'consolidated':
        return '已巩固';
      case 'mastered':
        return '已掌握';
      default:
        return '待复习';
    }
  }

  Future<void> _speak(ErrorLecture lecture) async {
    final speak = widget.speakLecture;
    if (speak == null) {
      return;
    }
    final text = [
      lecture.questionPreview,
      ...lecture.steps.map((step) => step.content),
    ].where((part) => part.isNotEmpty).join(' ');
    await speak(text);
  }

  Future<void> _submit() async {
    final submit = widget.submitVariant;
    if (submit == null) {
      return;
    }
    final result = await submit(_answerController.text.trim());
    setState(() {
      _resultLabel = result.correct ? _statusLabel(result.status) : '再试一次';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        child: FutureBuilder<ErrorLecture>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || snapshot.data == null) {
              return const Center(child: Text('错题精讲加载失败。'));
            }
            final lecture = snapshot.data!;
            final lectureSteps = lecture.steps
                .where(
                  (step) =>
                      step.stepType != 'variant_practice' &&
                      step.stepType != 'self_check_hint',
                )
                .toList();
            final hint = lecture.steps
                .where((step) => step.stepType == 'self_check_hint')
                .map((step) => step.content)
                .join(' ');
            return Column(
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
                      const Expanded(
                        child: Text(
                          '错题精讲',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(right: 20, top: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF2FF),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      '数学 · 逐步分解讲解',
                      style: TextStyle(
                        color: Color(0xFF3F7DF6),
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    children: [
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    '错题回顾 · 第 12 题',
                                    style: TextStyle(
                                      color: Color(0xFF7A726A),
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      setState(() => _collapsed = !_collapsed),
                                  child: Text(_collapsed ? '展开' : '收起'),
                                ),
                              ],
                            ),
                            if (!_collapsed) ...[
                              Text(
                                lecture.questionPreview,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      height: 44,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFE8E6),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '你的答案：${lecture.studentAnswer}',
                                        style: const TextStyle(
                                          color: Color(0xFFF0524A),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Container(
                                      height: 44,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE7F8F1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '正确答案：${lecture.correctAnswer}',
                                        style: const TextStyle(
                                          color: Color(0xFF219A72),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            if (widget.speakLecture != null) ...[
                              const SizedBox(height: 8),
                              FilledButton(
                                onPressed: () => _speak(lecture),
                                child: const Text('朗读精讲'),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...lectureSteps.map(
                        (step) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            child: ExpansionTile(
                            initiallyExpanded: true,
                            leading: CircleAvatar(
                              radius: 12,
                              backgroundColor: const Color(0xFFEAF2FF),
                              child: Text(
                                '${step.order}',
                                style: const TextStyle(
                                  color: Color(0xFF3F7DF6),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            title: Text(
                              _stepTitle(step),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    step.content,
                                    style: const TextStyle(
                                      color: Color(0xFF5D5853),
                                      height: 1.6,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            ),
                          ),
                        ),
                      ),
                      if (lecture.variantPrompt.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: const Color(0xFFFFB23F),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Text(
                                    '第5步 · 变式练习',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  CircleAvatar(
                                    radius: 11,
                                    backgroundColor: Color(0xFFFF7A66),
                                    child: Text(
                                      '新',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(lecture.variantPrompt),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _answerController,
                                decoration: InputDecoration(
                                  hintText: '写下你的答案',
                                  filled: true,
                                  fillColor: const Color(0xFFFFF8F0),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              FilledButton(
                                onPressed:
                                    widget.submitVariant == null ? null : _submit,
                                child: const Text('提交变式练习'),
                              ),
                              if (_resultLabel != null) ...[
                                const SizedBox(height: 8),
                                Text(_resultLabel!),
                              ],
                            ],
                          ),
                        ),
                      if (hint.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF4D6),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.lightbulb_outline,
                                color: Color(0xFFE08E12),
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '自查提示：$hint',
                                  style: const TextStyle(
                                    color: Color(0xFF7A5A2A),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
