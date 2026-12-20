import 'package:flutter/material.dart';

import '../../models/quiz_card.dart';

class QuizFeedbackScreen extends StatelessWidget {
  const QuizFeedbackScreen({
    super.key,
    required this.quiz,
    required this.selectedLabel,
    required this.grade,
    this.knowledgePoint = '当前知识点',
    this.mastery = 0.86,
    this.progressLabel = '3/5',
    this.onNext,
  });

  final QuizCard quiz;
  final String selectedLabel;
  final GradeResult grade;
  final String knowledgePoint;
  final double mastery;
  final String progressLabel;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final correct = grade.isCorrect == true;
    final percent = (mastery * 100).round();
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 20, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close, color: Color(0xFF2E2A26)),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: const LinearProgressIndicator(
                        value: 0.6,
                        minHeight: 10,
                        backgroundColor: Color(0xFFF3ECE3),
                        color: Color(0xFFFFB23F),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    progressLabel,
                    style: const TextStyle(
                      color: Color(0xFF7A726A),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FF),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        '程序型知识点 · 需要答对 90%',
                        style: TextStyle(
                          color: Color(0xFF3F7DF6),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    quiz.prompt,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2E2A26),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    '可以用竖式算一算，注意进位。',
                    style: TextStyle(color: Color(0xFF7A726A), fontSize: 14),
                  ),
                  const SizedBox(height: 14),
                  ...quiz.options.map((option) {
                    final selected = option.label == selectedLabel;
                    final ok = selected && correct;
                    final bad = selected && !correct;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: ok
                            ? const Color(0xFFF1FBF6)
                            : bad
                                ? const Color(0xFFFFF5F3)
                                : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: ok
                              ? const Color(0xFF2FB98A)
                              : bad
                                  ? const Color(0xFFFF7A66)
                                  : const Color(0xFFF0E6DA),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: ok
                                  ? const Color(0xFF2FB98A)
                                  : bad
                                      ? const Color(0xFFFF7A66)
                                      : const Color(0xFFF3ECE3),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              option.label,
                              style: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : const Color(0xFF7A726A),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              option.body,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (ok)
                            const Icon(Icons.check, color: Color(0xFF2FB98A)),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: correct
                          ? const Color(0xFFE7F8F1)
                          : const Color(0xFFFFF5F3),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: correct
                                ? const Color(0xFF2FB98A)
                                : const Color(0xFFFF7A66),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            correct ? Icons.check : Icons.close,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                correct ? '答对啦，真棒！' : '再想一想',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: correct
                                      ? const Color(0xFF219A72)
                                      : const Color(0xFFFF7A66),
                                ),
                              ),
                              if (grade.explanation.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  grade.explanation,
                                  style: const TextStyle(
                                    color: Color(0xFF7A726A),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (correct)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF4D6),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              '+5 经验值',
                              style: TextStyle(
                                color: Color(0xFFE08E12),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '“$knowledgePoint”掌握度',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: mastery.clamp(0, 1),
                                  minHeight: 10,
                                  backgroundColor: const Color(0xFFF3ECE3),
                                  color: const Color(0xFF2FB98A),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '$percent%',
                              style: const TextStyle(
                                color: Color(0xFF2FB98A),
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Row(
                          children: [
                            Expanded(
                              child: Text(
                                '再答对 1 题就能掌握这个知识点',
                                style: TextStyle(
                                  color: Color(0xFF7A726A),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            Text(
                              '掌握线 90%',
                              style: TextStyle(
                                color: Color(0xFFFF7A66),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1E8),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Text('🐉', style: TextStyle(fontSize: 28)),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '小火的开心值涨啦！',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                '开心值 78 → 81',
                                style: TextStyle(
                                  color: Color(0xFF7A726A),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: onNext ?? () => Navigator.of(context).maybePop(),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF2FB98A),
                      ),
                      child: const Text('下一题'),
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
