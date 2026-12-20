import 'package:flutter/material.dart';

import '../../models/exam_report.dart';
import 'exam_plan_screen.dart';

class ExamReportScreen extends StatelessWidget {
  const ExamReportScreen({
    super.key,
    required this.result,
    this.onGeneratePlan,
    this.onOpenLecture,
  });

  final ExamDiagnosisResult result;
  final VoidCallback? onGeneratePlan;
  final VoidCallback? onOpenLecture;

  Color _heatColor(ExamWeakPoint item) {
    switch (item.level) {
      case 'critical':
        return const Color(0xFFF0524A);
      case 'moderate':
        return const Color(0xFFFFB23F);
      case 'mild':
        return const Color(0xFFFFD98A);
      default:
        return item.accuracy >= 0.8
            ? const Color(0xFF2FB98A)
            : const Color(0xFFFFB23F);
    }
  }

  String _levelLabel(String level) {
    switch (level) {
      case 'critical':
        return '严重';
      case 'moderate':
        return '中等';
      case 'mild':
        return '轻微';
      default:
        return level;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accuracy = result.totalScore == 0
        ? 0
        : ((result.studentScore / result.totalScore) * 100).round();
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
                      '诊断报告',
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
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4C8DF6), Color(0xFF3F7DF6)],
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                result.examTitle,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '共 ${result.totalScore} 题',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${result.studentScore}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 44,
                                      height: 1,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '/ ${result.totalScore} 分',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '${result.studentScore} / ${result.totalScore}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 112,
                          height: 92,
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                '正确率',
                                style: TextStyle(color: Colors.white, fontSize: 13),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$accuracy%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Row(
                    children: [
                      Expanded(
                        child: Text(
                          '知识点热力图',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _Legend(color: Color(0xFFF0524A), label: '严重'),
                      SizedBox(width: 8),
                      _Legend(color: Color(0xFFFFB23F), label: '中等'),
                      SizedBox(width: 8),
                      _Legend(color: Color(0xFFFFD98A), label: '轻微'),
                      SizedBox(width: 8),
                      _Legend(color: Color(0xFF2FB98A), label: '掌握'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final item in result.weakPoints)
                        Container(
                          width: 104,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _heatColor(item),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            item.name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    '需要加油的知识点',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  ...result.weakPoints.map(
                    (item) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.fromLTRB(18, 14, 14, 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '正确率 ${(item.accuracy * 100).round()}%',
                                  style: const TextStyle(
                                    color: Color(0xFF7A726A),
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                GestureDetector(
                                  onTap: onOpenLecture,
                                  child: const Text(
                                    '看错题精讲 ›',
                                    style: TextStyle(
                                      color: Color(0xFF3F7DF6),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: item.level == 'critical'
                                  ? const Color(0xFFFFE8E6)
                                  : const Color(0xFFFFF4D6),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _levelLabel(item.level),
                              style: TextStyle(
                                color: item.level == 'critical'
                                    ? const Color(0xFFF0524A)
                                    : const Color(0xFFE08E12),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF2FF),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Row(
                      children: [
                        Text('👩‍🏫', style: TextStyle(fontSize: 28)),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '李老师的建议',
                                style: TextStyle(
                                  color: Color(0xFF3F7DF6),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                '进位加法多练竖式，算完用减法验算一下。',
                                style: TextStyle(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...result.actions.map(
                    (action) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(action.description),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: onGeneratePlan ??
                          () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const ExamPlanScreen(),
                              ),
                            );
                          },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF3F7DF6),
                      ),
                      child: const Text('一键生成巩固计划'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    '计划会加入首页的“待完成”',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFA89F95), fontSize: 12),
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

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF7A726A), fontSize: 11),
        ),
      ],
    );
  }
}
