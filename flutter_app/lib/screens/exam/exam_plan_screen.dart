import 'package:flutter/material.dart';

class ExamPlanScreen extends StatelessWidget {
  const ExamPlanScreen({super.key, this.onStartTask});

  final VoidCallback? onStartTask;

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
                      '巩固计划',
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
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF36BF92), Color(0xFF2FB98A)],
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '根据期中试卷为你安排',
                                style: TextStyle(color: Colors.white, fontSize: 12),
                              ),
                              SizedBox(height: 6),
                              Text(
                                '5 个任务 · 约 55 分钟',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                '建议 12 月 26 日前完成',
                                style: TextStyle(color: Colors.white, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.emoji_events, color: Colors.white, size: 36),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF3F7DF6),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Text(
                            '立即巩固',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Text(
                            '复习日程',
                            style: TextStyle(
                              color: Color(0xFF7A726A),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _TaskCard(
                    index: '1',
                    tag: '重新学习',
                    title: '万以内的进位加法',
                    detail: '严重薄弱 · 讲解 + 6 道练习 · 15 分钟',
                    background: const Color(0xFFFFE9E4),
                    color: const Color(0xFFFF7A66),
                    onStart: onStartTask,
                  ),
                  _TaskCard(
                    index: '2',
                    tag: '针对性练习',
                    title: '万以内的进位减法',
                    detail: '中等薄弱 · 8 道练习 · 12 分钟',
                    background: const Color(0xFFFFF2D9),
                    color: const Color(0xFFE08E12),
                    onStart: onStartTask,
                  ),
                  _TaskCard(
                    index: '3',
                    tag: '小测验',
                    title: '进位加法与退位减法',
                    detail: '重测 5 道题 · 10 分钟',
                    background: const Color(0xFFE7F0FF),
                    color: const Color(0xFF3F7DF6),
                    onStart: onStartTask,
                  ),
                  const SizedBox(height: 8),
                  const Row(
                    children: [
                      Expanded(
                        child: Text(
                          '接下来的复习日程',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '按记忆规律自动安排',
                        style: TextStyle(color: Color(0xFFA89F95), fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const _ReviewEvent(
                    when: '明天',
                    date: '12/20',
                    title: '复习：万以内的进位加法',
                    color: Color(0xFFFF7A66),
                  ),
                  const _ReviewEvent(
                    when: '3 天后',
                    date: '12/22',
                    title: '复习：经过时间的计算',
                    color: Color(0xFFFFB23F),
                  ),
                  const _ReviewEvent(
                    when: '1 周后',
                    date: '12/26',
                    title: '复习：万以内的退位减法',
                    color: Color(0xFF3F7DF6),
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

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.index,
    required this.tag,
    required this.title,
    required this.detail,
    required this.background,
    required this.color,
    this.onStart,
  });

  final String index;
  final String tag;
  final String title;
  final String detail;
  final Color background;
  final Color color;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: background, shape: BoxShape.circle),
            child: Text(
              index,
              style: TextStyle(color: color, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    tag,
                    style: TextStyle(color: color, fontSize: 11),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: const TextStyle(color: Color(0xFF7A726A), fontSize: 12),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: onStart,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2FB98A),
              minimumSize: const Size(64, 36),
            ),
            child: const Text('开始'),
          ),
        ],
      ),
    );
  }
}

class _ReviewEvent extends StatelessWidget {
  const _ReviewEvent({
    required this.when,
    required this.date,
    required this.title,
    required this.color,
  });

  final String when;
  final String date;
  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 52,
            child: Text(when, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFF3ECE3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              date,
              style: const TextStyle(color: Color(0xFFA89F95), fontSize: 12),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(title)),
        ],
      ),
    );
  }
}
