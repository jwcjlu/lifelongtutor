import 'package:flutter/material.dart';

import '../../models/learning_archive.dart';

typedef ArchiveLoader = Future<LearningArchive> Function();

class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({
    super.key,
    required this.loadArchive,
    this.nickname = '小明',
    this.onOpenHome,
    this.onOpenCourse,
    this.onOpenExam,
    this.onOpenMine,
  });

  final ArchiveLoader loadArchive;
  final String nickname;
  final VoidCallback? onOpenHome;
  final VoidCallback? onOpenCourse;
  final VoidCallback? onOpenExam;
  final VoidCallback? onOpenMine;

  static const _badges = [
    ('初次上课', Color(0xFFE7F0FF), Color(0xFF3F7DF6), false),
    ('连续 7 天', Color(0xFFFFE9E4), Color(0xFFFF7A66), false),
    ('口算小能手', Color(0xFFFFF2D9), Color(0xFFE08E12), false),
    ('试卷侦探', Color(0xFFEEE9FF), Color(0xFF8B6CF0), false),
    ('攻克难点', Color(0xFFDFF6EC), Color(0xFF2FB98A), false),
    ('阅读之星', Color(0xFFFFE9E4), Color(0xFFFF7A66), false),
    ('连续 30 天', Color(0xFFF3ECE3), Color(0xFFA89F95), true),
    ('全科进步', Color(0xFFF3ECE3), Color(0xFFA89F95), true),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<LearningArchive>(
          future: loadArchive(),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || snapshot.data == null) {
              return const Center(child: Text('学习档案加载失败。'));
            }
            final items = snapshot.data!.items;
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              '成就与学习档案',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFE3D3),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              nickname,
                              style: const TextStyle(
                                color: Color(0xFFFF7A66),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            _StatCell(value: '3 本', label: '学过的教材'),
                            _StatCell(
                              value: '41 个',
                              label: '已掌握知识点',
                              showDivider: true,
                            ),
                            _StatCell(
                              value: '26 小时',
                              label: '总学习时长',
                              showDivider: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Row(
                        children: [
                          Expanded(
                            child: Text(
                              '徽章墙',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '已获得 6 / 10',
                            style: TextStyle(
                              color: Color(0xFFA89F95),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      GridView.count(
                        crossAxisCount: 4,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 6,
                        childAspectRatio: 0.78,
                        children: [
                          for (final badge in _badges)
                            Column(
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: badge.$2,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    badge.$4 ? Icons.lock : Icons.emoji_events,
                                    color: badge.$3,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  badge.$1,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: badge.$4
                                        ? const Color(0xFFA89F95)
                                        : const Color(0xFF2E2A26),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Row(
                        children: [
                          Expanded(
                            child: Text(
                              '12 月打卡',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '本月学习 15 天',
                            style: TextStyle(
                              color: Color(0xFFA89F95),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const _Calendar(),
                      const SizedBox(height: 16),
                      const Text(
                        '学习历程',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const _TimelineEvent(
                        date: '2026.12',
                        title: '期中试卷诊断 · 正确率 83%',
                        color: Color(0xFFFF7A66),
                      ),
                      const _TimelineEvent(
                        date: '2026.11',
                        title: '掌握 “时间单位的换算”',
                        color: Color(0xFF2FB98A),
                      ),
                      const _TimelineEvent(
                        date: '2026.09',
                        title: '开始学习人教版三年级上册',
                        color: Color(0xFF3F7DF6),
                      ),
                      const _TimelineEvent(
                        date: '2026.06',
                        title: '完成二年级数学下册',
                        color: Color(0xFFFFB23F),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        '学习档案',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (items.isEmpty)
                        const Text('还没有学习记录。')
                      else
                        ...items.map(
                          (item) => Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Expanded(child: Text(item.name)),
                                Text(
                                  '掌握度 ${(item.mastery * 100).round()}% · ${item.level}',
                                  style: const TextStyle(
                                    color: Color(0xFF7A726A),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                _ArchiveBottomNav(
                  onHome: onOpenHome ?? () => Navigator.of(context).maybePop(),
                  onCourse: onOpenCourse,
                  onExam: onOpenExam,
                  onMine: onOpenMine,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.value,
    required this.label,
    this.showDivider = false,
  });

  final String value;
  final String label;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: showDivider
              ? const Border(
                  left: BorderSide(color: Color(0xFFF0E6DA)),
                )
              : null,
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                color: Color(0xFF3F7DF6),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF7A726A)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Calendar extends StatelessWidget {
  const _Calendar();

  @override
  Widget build(BuildContext context) {
    const weekdays = ['一', '二', '三', '四', '五', '六', '日'];
    const offDays = {4, 11, 14, 20};
    return Column(
      children: [
        Row(
          children: [
            for (final day in weekdays)
              Expanded(
                child: Text(
                  day,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFA89F95), fontSize: 12),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          children: [
            for (var day = 1; day <= 20; day++)
              Center(
                child: Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: offDays.contains(day)
                        ? const Color(0xFFEFE7DD)
                        : const Color(0xFFFFB23F),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$day',
                    style: TextStyle(
                      color: offDays.contains(day)
                          ? const Color(0xFFB5ACA2)
                          : Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _TimelineEvent extends StatelessWidget {
  const _TimelineEvent({
    required this.date,
    required this.title,
    required this.color,
  });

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
          const SizedBox(width: 12),
          SizedBox(
            width: 56,
            child: Text(
              date,
              style: const TextStyle(color: Color(0xFF7A726A), fontSize: 13),
            ),
          ),
          Expanded(child: Text(title)),
        ],
      ),
    );
  }
}

class _ArchiveBottomNav extends StatelessWidget {
  const _ArchiveBottomNav({
    this.onHome,
    this.onCourse,
    this.onExam,
    this.onMine,
  });

  final VoidCallback? onHome;
  final VoidCallback? onCourse;
  final VoidCallback? onExam;
  final VoidCallback? onMine;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 88,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _NavItem(icon: Icons.home_outlined, label: '首页', onTap: onHome),
            _NavItem(
              icon: Icons.menu_book_outlined,
              label: '课程',
              onTap: onCourse,
            ),
            Expanded(
              child: GestureDetector(
                onTap: onExam,
                child: const Column(
                  children: [
                    SizedBox(height: 8),
                    Icon(Icons.photo_camera, color: Color(0xFFFF7A66)),
                    Text(
                      '拍试卷',
                      style: TextStyle(fontSize: 12, color: Color(0xFFA89F95)),
                    ),
                  ],
                ),
              ),
            ),
            const _NavItem(
              icon: Icons.emoji_events_outlined,
              label: '成就',
              active: true,
            ),
            _NavItem(
              icon: Icons.person_outline,
              label: '我的',
              onTap: onMine,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    this.active = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? const Color(0xFF3F7DF6) : const Color(0xFFA89F95);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            const SizedBox(height: 6),
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
