import 'package:flutter/material.dart';

class PracticePlanScreen extends StatelessWidget {
  const PracticePlanScreen({
    super.key,
    this.onOpenErrorBook,
    this.onOpenBank,
    this.onOpenHome,
    this.onOpenCourse,
    this.onOpenExam,
    this.onOpenArchive,
    this.onOpenMine,
    this.onCreatePlan,
  });

  final VoidCallback? onOpenErrorBook;
  final VoidCallback? onOpenBank;
  final VoidCallback? onOpenHome;
  final VoidCallback? onOpenCourse;
  final VoidCallback? onOpenExam;
  final VoidCallback? onOpenArchive;
  final VoidCallback? onOpenMine;
  final Future<void> Function()? onCreatePlan;

  static const _plans = [
    _PlanItem(
      icon: Icons.lightbulb_outline,
      iconBg: Color(0xFFE7F0FF),
      iconColor: Color(0xFF3F7DF6),
      kind: '按知识点集中攻克',
      title: '万以内进位加法 · 5 道错题',
      progress: 0.45,
      progressColor: Color(0xFF3F7DF6),
      detail: '已完成 5/10 题 · 正确率 75%',
    ),
    _PlanItem(
      icon: Icons.replay,
      iconBg: Color(0xFFFFE9E4),
      iconColor: Color(0xFFFF7A66),
      kind: '按错误类型专项训练',
      title: '计算错误防错速算 · 7 道错题',
      progress: 0.28,
      progressColor: Color(0xFFFF7A66),
      detail: '已完成 2/7 题 · 正确率 50%',
    ),
    _PlanItem(
      icon: Icons.description_outlined,
      iconBg: Color(0xFFFFF2D9),
      iconColor: Color(0xFFE08E12),
      kind: '考前综合复习',
      title: '期中模拟卷 · 12 题',
      progress: 0,
      progressColor: Color(0xFFFFB23F),
      detail: '已完成 0/12 题 · 待开始',
    ),
    _PlanItem(
      icon: Icons.calendar_today_outlined,
      iconBg: Color(0xFFDFF6EC),
      iconColor: Color(0xFF2FB98A),
      kind: '每日 3 题',
      title: '今日待复习 3 道',
      progress: 0.66,
      progressColor: Color(0xFF2FB98A),
      detail: '连续答对 2 次升级已掌握',
    ),
  ];

  static const _tagGroups = [
    _TagGroup('错误类型', [
      _TagChip('计算错误 14', Color(0xFFFFE9E4), Color(0xFFFF7A66)),
      _TagChip('审题不清 9', Color(0xFFFFE9E4), Color(0xFFFF7A66)),
      _TagChip('概念混淆 6', Color(0xFFFFE9E4), Color(0xFFFF7A66)),
      _TagChip('公式用错 4', Color(0xFFFFE9E4), Color(0xFFFF7A66)),
    ]),
    _TagGroup('难度', [
      _TagChip('简单 12', Color(0xFFDFF6EC), Color(0xFF219A72)),
      _TagChip('中等 17', Color(0xFFDFF6EC), Color(0xFF219A72)),
      _TagChip('较难 7', Color(0xFFDFF6EC), Color(0xFF219A72)),
    ]),
    _TagGroup('来源', [
      _TagChip('课后作业 11', Color(0xFFFFF2D9), Color(0xFFE08E12)),
      _TagChip('单元测试 8', Color(0xFFFFF2D9), Color(0xFFE08E12)),
      _TagChip('期中考试 6', Color(0xFFFFF2D9), Color(0xFFE08E12)),
      _TagChip('家长导入 5', Color(0xFFFFF2D9), Color(0xFFE08E12)),
    ]),
    _TagGroup('状态', [
      _TagChip('待复习 12', Color(0xFFFFE9E4), Color(0xFFFF7A66)),
      _TagChip('复习中 9', Color(0xFFFFF2D9), Color(0xFFE08E12)),
      _TagChip('已巩固 8', Color(0xFFE7F0FF), Color(0xFF3F7DF6)),
      _TagChip('已掌握 7', Color(0xFFDFF6EC), Color(0xFF219A72)),
    ]),
    _TagGroup('自定义', [
      _TagChip('粗心大意 5', Color(0xFFEEE9FF), Color(0xFF8B6CF0)),
      _TagChip('考前必看 3', Color(0xFFEEE9FF), Color(0xFF8B6CF0)),
    ], showNew: true),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  const Text(
                    '错题管理',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3ECE3),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      children: [
                        _TabChip(
                          label: '错题本',
                          onTap: onOpenErrorBook ??
                              () => Navigator.of(context).maybePop(),
                        ),
                        _TabChip(label: '题库', onTap: onOpenBank),
                        const _TabChip(label: '练习计划', active: true),
                        const _TabChip(label: '标签管理'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          '活跃练习计划',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Text(
                        '计划历史 ›',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF7A726A),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onCreatePlan == null
                            ? null
                            : () {
                                onCreatePlan!();
                              },
                        child: Container(
                          height: 30,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF3F7DF6),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Text(
                            '＋ 创建新计划',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ..._plans.map((plan) => _PlanCard(plan: plan)),
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      Expanded(
                        child: Text(
                          '标签管理',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '编辑',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF3F7DF6),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < _tagGroups.length; i++)
                          _TagRow(
                            group: _tagGroups[i],
                            showDivider: i != _tagGroups.length - 1,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _PlanBottomNav(
              onHome: onOpenHome ?? () => Navigator.of(context).maybePop(),
              onCourse: onOpenCourse,
              onExam: onOpenExam,
              onArchive: onOpenArchive,
              onMine: onOpenMine,
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanItem {
  const _PlanItem({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.kind,
    required this.title,
    required this.progress,
    required this.progressColor,
    required this.detail,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String kind;
  final String title;
  final double progress;
  final Color progressColor;
  final String detail;
}

class _TagGroup {
  const _TagGroup(this.name, this.tags, {this.showNew = false});

  final String name;
  final List<_TagChip> tags;
  final bool showNew;
}

class _TagChip {
  const _TagChip(this.label, this.bg, this.fg);

  final String label;
  final Color bg;
  final Color fg;
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan});

  final _PlanItem plan;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: plan.iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(plan.icon, color: plan.iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.kind,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: plan.iconColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  plan.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    SizedBox(
                      width: 90,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: plan.progress,
                          minHeight: 6,
                          backgroundColor: const Color(0xFFF3ECE3),
                          color: plan.progressColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        plan.detail,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF7A726A),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFFA89F95), size: 18),
        ],
      ),
    );
  }
}

class _TagRow extends StatelessWidget {
  const _TagRow({required this.group, required this.showDivider});

  final _TagGroup group;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: Color(0xFFF0E6DA)))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 56,
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                group.name,
                style: const TextStyle(fontSize: 13, color: Color(0xFF7A726A)),
              ),
            ),
          ),
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final tag in group.tags)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: tag.bg,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      tag.label,
                      style: TextStyle(
                        color: tag.fg,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (group.showNew)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: const Color(0xFFD9CFC3),
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: const Text(
                      '＋ 新建',
                      style: TextStyle(
                        color: Color(0xFF7A726A),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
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

class _TabChip extends StatelessWidget {
  const _TabChip({required this.label, this.active = false, this.onTap});

  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: active ? const Color(0xFF3F7DF6) : const Color(0xFF7A726A),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanBottomNav extends StatelessWidget {
  const _PlanBottomNav({
    this.onHome,
    this.onCourse,
    this.onExam,
    this.onArchive,
    this.onMine,
  });

  final VoidCallback? onHome;
  final VoidCallback? onCourse;
  final VoidCallback? onExam;
  final VoidCallback? onArchive;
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
            _NavItem(
              icon: Icons.emoji_events_outlined,
              label: '成就',
              onTap: onArchive,
            ),
            _NavItem(icon: Icons.person_outline, label: '我的', onTap: onMine),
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
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            const SizedBox(height: 6),
            Icon(icon, color: Color(0xFFA89F95), size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFA89F95),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
