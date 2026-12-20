import 'package:flutter/material.dart';

class ExamAnalyzingScreen extends StatelessWidget {
  const ExamAnalyzingScreen({
    super.key,
    this.examTitle = '三年级数学期中考试',
    this.textbookLabel = '人教版数学三上',
    this.teacherName = '李老师',
    this.onOpenReport,
  });

  final String examTitle;
  final String textbookLabel;
  final String teacherName;
  final VoidCallback? onOpenReport;

  static const _steps = [
    ('done', '识别试卷上的题目', '已完成 · 共 24 道题'),
    ('done', '读懂每道题考什么', '已完成'),
    ('doing', '对应到教材知识点', '正在进行…'),
    ('wait', '诊断薄弱环节和错误原因', '等待中'),
    ('wait', '生成诊断报告', '等待中'),
  ];

  @override
  Widget build(BuildContext context) {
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
                  const Expanded(
                    child: Text(
                      '正在分析试卷',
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
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  SizedBox(
                    height: 150,
                    child: Center(
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFE6DC),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Text('👩‍🏫', style: TextStyle(fontSize: 52)),
                      ),
                    ),
                  ),
                  Text(
                    '$teacherName正在认真看你的试卷',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$examTitle · $textbookLabel',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF7A726A),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < _steps.length; i++)
                          _StepRow(
                            state: _steps[i].$1,
                            title: _steps[i].$2,
                            detail: _steps[i].$3,
                            last: i == _steps.length - 1,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: const LinearProgressIndicator(
                      value: 0.52,
                      minHeight: 10,
                      backgroundColor: Color(0xFFF3ECE3),
                      color: Color(0xFFFF7A66),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '52%',
                      style: TextStyle(
                        color: Color(0xFFFF7A66),
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4D6),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.lightbulb_outline, color: Color(0xFFE08E12)),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '小提示：做错的题不是坏事，\n它们会告诉我们下一步学什么。',
                            style: TextStyle(
                              color: Color(0xFF7A5A2A),
                              fontSize: 13,
                              height: 1.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextButton(
                    onPressed: onOpenReport,
                    child: const Text(
                      '查看诊断报告 ›',
                      style: TextStyle(
                        color: Color(0xFF3F7DF6),
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.state,
    required this.title,
    required this.detail,
    required this.last,
  });

  final String state;
  final String title;
  final String detail;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final done = state == 'done';
    final doing = state == 'doing';
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: done
                      ? const Color(0xFF2FB98A)
                      : doing
                          ? const Color(0xFFFF7A66)
                          : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: done
                        ? const Color(0xFF2FB98A)
                        : doing
                            ? const Color(0xFFFF7A66)
                            : const Color(0xFFD9CFC3),
                    width: 2.5,
                  ),
                ),
                child: done
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : doing
                        ? Center(
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                          )
                        : null,
              ),
              if (!last)
                Container(
                  width: 2.5,
                  height: 22,
                  color: done ? const Color(0xFF2FB98A) : const Color(0xFFE6DCD0),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: state == 'wait' ? FontWeight.w500 : FontWeight.w700,
                    color: state == 'wait'
                        ? const Color(0xFFA89F95)
                        : const Color(0xFF2E2A26),
                  ),
                ),
                Text(
                  detail,
                  style: TextStyle(
                    fontSize: 12,
                    color: doing
                        ? const Color(0xFFFF7A66)
                        : const Color(0xFFA89F95),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
