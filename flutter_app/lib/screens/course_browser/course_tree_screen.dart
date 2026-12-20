import 'package:flutter/material.dart';

import '../../models/student_profile.dart';
import '../../models/textbook.dart';

typedef TextbookDetailLoader = Future<TextbookDetail> Function(String textbookId);
typedef ProfileLoader = Future<StudentProfile> Function();

enum KnowledgeState { done, doing, todo, lock }

class CourseTreeScreen extends StatefulWidget {
  const CourseTreeScreen({
    super.key,
    required this.textbookId,
    required this.loadDetail,
    required this.loadProfile,
    this.onOpenLesson,
    this.onSwitchTextbook,
    this.onOpenHome,
    this.onOpenExam,
    this.onOpenArchive,
    this.onOpenMine,
  });

  final String textbookId;
  final TextbookDetailLoader loadDetail;
  final ProfileLoader loadProfile;
  final VoidCallback? onOpenLesson;
  final VoidCallback? onSwitchTextbook;
  final VoidCallback? onOpenHome;
  final VoidCallback? onOpenExam;
  final VoidCallback? onOpenArchive;
  final VoidCallback? onOpenMine;

  @override
  State<CourseTreeScreen> createState() => _CourseTreeScreenState();
}

class _CourseTreeScreenState extends State<CourseTreeScreen> {
  late Future<_CourseData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_CourseData> _load() async {
    final detail = await widget.loadDetail(widget.textbookId);
    final profile = await widget.loadProfile();
    return _CourseData(detail: detail, profile: profile);
  }

  StudentTextbook? _progress(StudentProfile profile) {
    for (final item in profile.enrolledTextbooks) {
      if (item.textbookId == widget.textbookId) {
        return item;
      }
    }
    return null;
  }

  List<KnowledgeState> _states(TextbookDetail detail, int completed) {
    final total = detail.modules.fold<int>(
      0,
      (sum, module) => sum + module.knowledgePoints.length,
    );
    final states = <KnowledgeState>[];
    var seenDoing = false;
    var seenTodo = false;
    for (var i = 0; i < total; i++) {
      if (i < completed) {
        states.add(KnowledgeState.done);
      } else if (!seenDoing) {
        states.add(KnowledgeState.doing);
        seenDoing = true;
      } else if (!seenTodo) {
        states.add(KnowledgeState.todo);
        seenTodo = true;
      } else {
        states.add(KnowledgeState.lock);
      }
    }
    return states;
  }

  String _label(KnowledgeState state) {
    switch (state) {
      case KnowledgeState.done:
        return '已掌握';
      case KnowledgeState.doing:
        return '学习中';
      case KnowledgeState.todo:
        return '未开始';
      case KnowledgeState.lock:
        return '未解锁';
    }
  }

  Color _pillBg(KnowledgeState state) {
    switch (state) {
      case KnowledgeState.done:
        return const Color(0xFFE7F8F1);
      case KnowledgeState.doing:
        return const Color(0xFFEAF2FF);
      case KnowledgeState.todo:
      case KnowledgeState.lock:
        return const Color(0xFFF3ECE3);
    }
  }

  Color _pillFg(KnowledgeState state) {
    switch (state) {
      case KnowledgeState.done:
        return const Color(0xFF2FB98A);
      case KnowledgeState.doing:
        return const Color(0xFF3F7DF6);
      case KnowledgeState.todo:
      case KnowledgeState.lock:
        return const Color(0xFFA89F95);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<_CourseData>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || snapshot.data == null) {
              return const Center(child: Text('课程加载失败，请稍后再试。'));
            }
            final data = snapshot.data!;
            final book = data.detail.textbook;
            final progress = _progress(data.profile);
            final completed = progress?.completedKps ?? 0;
            final total = progress?.totalKps ?? book.knowledgePoints;
            final percent = ((progress?.overallMastery ?? 0) * 100).round();
            final states = _states(data.detail, completed);
            var cursor = 0;
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              '课程',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF2E2A26),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: widget.onSwitchTextbook,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    book.name,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  const Icon(
                                    Icons.keyboard_arrow_down,
                                    size: 16,
                                    color: Color(0xFF7A726A),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF4C8DF6), Color(0xFF3F7DF6)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    book.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '已掌握 $completed / $total 个知识点',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(99),
                                    child: LinearProgressIndicator(
                                      value: (percent / 100).clamp(0, 1),
                                      minHeight: 7,
                                      backgroundColor: Colors.white30,
                                      color: const Color(0xFFFFB23F),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '$percent%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Wrap(
                        spacing: 18,
                        children: [
                          _LegendDot(color: Color(0xFF2FB98A), label: '已掌握'),
                          _LegendDot(color: Color(0xFF3F7DF6), label: '学习中'),
                          _LegendDot(color: Color(0xFFD9CFC3), label: '未开始'),
                          _LegendDot(color: Color(0xFFE6DCD0), label: '未解锁'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...data.detail.modules.map((module) {
                        final start = cursor;
                        cursor += module.knowledgePoints.length;
                        final unitStates = states.sublist(
                          start,
                          start + module.knowledgePoints.length,
                        );
                        final mastered = unitStates
                            .where((state) => state == KnowledgeState.done)
                            .length;
                        return _UnitBlock(
                          module: module,
                          mastered: mastered,
                          states: unitStates,
                          labelOf: _label,
                          pillBg: _pillBg,
                          pillFg: _pillFg,
                          onOpenLesson: widget.onOpenLesson,
                        );
                      }),
                    ],
                  ),
                ),
                _CourseBottomNav(
                  onHome: widget.onOpenHome ??
                      () => Navigator.of(context).maybePop(),
                  onExam: widget.onOpenExam,
                  onArchive: widget.onOpenArchive,
                  onMine: widget.onOpenMine,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CourseData {
  const _CourseData({required this.detail, required this.profile});

  final TextbookDetail detail;
  final StudentProfile profile;
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF7A726A), fontSize: 12),
        ),
      ],
    );
  }
}

class _UnitBlock extends StatelessWidget {
  const _UnitBlock({
    required this.module,
    required this.mastered,
    required this.states,
    required this.labelOf,
    required this.pillBg,
    required this.pillFg,
    this.onOpenLesson,
  });

  final TextbookModule module;
  final int mastered;
  final List<KnowledgeState> states;
  final String Function(KnowledgeState) labelOf;
  final Color Function(KnowledgeState) pillBg;
  final Color Function(KnowledgeState) pillFg;
  final VoidCallback? onOpenLesson;

  String _chineseOrder(int order) {
    const digits = ['零', '一', '二', '三', '四', '五', '六', '七', '八', '九', '十'];
    if (order >= 0 && order < digits.length) {
      return digits[order];
    }
    return '$order';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 8),
          child: Row(
            children: [
              const Icon(Icons.keyboard_arrow_down, color: Color(0xFF7A726A)),
              Expanded(
                child: Text(
                  '第${_chineseOrder(module.order)}单元 · ${module.name}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '$mastered / ${module.knowledgePoints.length}',
                style: const TextStyle(color: Color(0xFFA89F95), fontSize: 13),
              ),
            ],
          ),
        ),
        ...List.generate(module.knowledgePoints.length, (index) {
          final kp = module.knowledgePoints[index];
          final state = states[index];
          final locked = state == KnowledgeState.lock;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: locked ? null : onOpenLesson,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Row(
                    children: [
                      _StateIcon(state: state),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          kp.name,
                          style: TextStyle(
                            fontSize: 15,
                            color: locked
                                ? const Color(0xFFA89F95)
                                : const Color(0xFF2E2A26),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: pillBg(state),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          labelOf(state),
                          style: TextStyle(
                            color: pillFg(state),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _StateIcon extends StatelessWidget {
  const _StateIcon({required this.state});

  final KnowledgeState state;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Widget child;
    switch (state) {
      case KnowledgeState.done:
        bg = const Color(0xFF2FB98A);
        child = const Icon(Icons.check, color: Colors.white, size: 16);
      case KnowledgeState.doing:
        bg = const Color(0xFF3F7DF6);
        child = const Icon(Icons.play_arrow, color: Colors.white, size: 16);
      case KnowledgeState.todo:
        bg = Colors.white;
        child = const SizedBox.shrink();
      case KnowledgeState.lock:
        bg = const Color(0xFFF3ECE3);
        child = const Icon(Icons.lock, color: Color(0xFFA89F95), size: 14);
    }
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: state == KnowledgeState.todo
            ? Border.all(color: const Color(0xFFD9CFC3), width: 2)
            : null,
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

class _CourseBottomNav extends StatelessWidget {
  const _CourseBottomNav({
    this.onHome,
    this.onExam,
    this.onArchive,
    this.onMine,
  });

  final VoidCallback? onHome;
  final VoidCallback? onExam;
  final VoidCallback? onArchive;
  final VoidCallback? onMine;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 88,
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _NavItem(
              icon: Icons.home_outlined,
              label: '首页',
              onTap: onHome,
            ),
            const _NavItem(
              icon: Icons.menu_book_outlined,
              label: '课程',
              active: true,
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
