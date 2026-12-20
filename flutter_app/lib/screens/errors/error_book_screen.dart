import 'package:flutter/material.dart';

import '../../models/error_record.dart';

typedef ErrorLoader = Future<List<ErrorRecord>> Function();
typedef ErrorAdvancer = Future<ErrorRecord> Function(String questionId, String event);
typedef OpenErrorLecture = void Function(String questionId);

class ErrorBookScreen extends StatefulWidget {
  const ErrorBookScreen({
    super.key,
    required this.loadErrors,
    required this.advanceError,
    this.onOpenLecture,
    this.onOpenBank,
    this.onOpenPlan,
    this.onOpenHome,
    this.onOpenCourse,
    this.onOpenExam,
    this.onOpenArchive,
    this.onOpenMine,
    this.onAddToPlan,
    this.onEditTags,
    this.onExportPdf,
  });

  final ErrorLoader loadErrors;
  final ErrorAdvancer advanceError;
  final OpenErrorLecture? onOpenLecture;
  final VoidCallback? onOpenBank;
  final VoidCallback? onOpenPlan;
  final VoidCallback? onOpenHome;
  final VoidCallback? onOpenCourse;
  final VoidCallback? onOpenExam;
  final VoidCallback? onOpenArchive;
  final VoidCallback? onOpenMine;
  final Future<void> Function(List<String> questionIds)? onAddToPlan;
  final Future<void> Function(List<String> questionIds)? onEditTags;
  final Future<void> Function(List<String> questionIds)? onExportPdf;

  @override
  State<ErrorBookScreen> createState() => _ErrorBookScreenState();
}

class _ErrorBookScreenState extends State<ErrorBookScreen> {
  late Future<List<ErrorRecord>> _future;
  List<ErrorRecord> _errors = const [];
  final Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<ErrorRecord>> _load() async {
    final errors = await widget.loadErrors();
    _errors = errors;
    _selected
      ..clear()
      ..addAll(errors.take(2).map((item) => item.questionId));
    return errors;
  }

  Future<void> _openItem(ErrorRecord item) async {
    final updated = await widget.advanceError(item.questionId, 'opened_lecture');
    setState(() {
      _errors = [
        for (final current in _errors)
          current.questionId == updated.questionId ? updated : current,
      ];
      _future = Future.value(_errors);
    });
    widget.onOpenLecture?.call(item.questionId);
  }

  Color _statusBg(String status) {
    switch (status) {
      case 'reviewing':
        return const Color(0xFFFFF2D9);
      case 'consolidated':
        return const Color(0xFFE7F0FF);
      case 'mastered':
        return const Color(0xFFDFF6EC);
      default:
        return const Color(0xFFFFE9E4);
    }
  }

  Color _statusFg(String status) {
    switch (status) {
      case 'reviewing':
        return const Color(0xFFE08E12);
      case 'consolidated':
        return const Color(0xFF3F7DF6);
      case 'mastered':
        return const Color(0xFF219A72);
      default:
        return const Color(0xFFFF7A66);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<List<ErrorRecord>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const Center(child: Text('错题本加载失败。'));
            }
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 140),
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              '错题管理',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFE9E4),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: const Text(
                              '共 36 道错题',
                              style: TextStyle(
                                color: Color(0xFFFF7A66),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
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
                            const _TabChip(label: '错题本', active: true),
                            _TabChip(label: '题库', onTap: widget.onOpenBank),
                            _TabChip(label: '练习计划', onTap: widget.onOpenPlan),
                            _TabChip(label: '标签管理', onTap: widget.onOpenPlan),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChip(label: '学科：数学', active: true),
                            _FilterChip(label: '知识点'),
                            _FilterChip(label: '错误类型'),
                            _FilterChip(label: '来源'),
                            _FilterChip(label: '状态'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const _StatsCard(),
                      const SizedBox(height: 16),
                      const Row(
                        children: [
                          Expanded(
                            child: Text(
                              '错题列表',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '按录入时间 ▾',
                            style: TextStyle(
                              color: Color(0xFF7A726A),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (_errors.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: Text('还没有错题。')),
                        )
                      else
                        ..._errors.map((item) {
                          final selected = _selected.contains(item.questionId);
                          return GestureDetector(
                            onTap: () => _openItem(item),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            if (selected) {
                                              _selected.remove(item.questionId);
                                            } else {
                                              _selected.add(item.questionId);
                                            }
                                          });
                                        },
                                        child: Container(
                                          width: 22,
                                          height: 22,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: selected
                                                ? const Color(0xFF3F7DF6)
                                                : Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            border: Border.all(
                                              color: selected
                                                  ? const Color(0xFF3F7DF6)
                                                  : const Color(0xFFD9CFC3),
                                            ),
                                          ),
                                          child: selected
                                              ? const Icon(
                                                  Icons.check,
                                                  size: 14,
                                                  color: Colors.white,
                                                )
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          item.questionPreview,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _statusBg(item.status),
                                          borderRadius:
                                              BorderRadius.circular(99),
                                        ),
                                        child: Text(
                                          item.statusLabel,
                                          style: TextStyle(
                                            color: _statusFg(item.status),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 32),
                                    child: Row(
                                      children: [
                                        _Tag(
                                          label: item.subject == 'math'
                                              ? '三年级数学'
                                              : item.subject,
                                          bg: const Color(0xFFE7F0FF),
                                          fg: const Color(0xFF3F7DF6),
                                        ),
                                        const Spacer(),
                                        const Text(
                                          '12-15 录入',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFFA89F95),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
                _BatchBar(
                  selectedCount: _selected.length,
                  onAddToPlan: widget.onAddToPlan == null
                      ? null
                      : () => widget.onAddToPlan!(_selected.toList()),
                  onEditTags: widget.onEditTags == null
                      ? null
                      : () => widget.onEditTags!(_selected.toList()),
                  onExportPdf: widget.onExportPdf == null
                      ? null
                      : () => widget.onExportPdf!(_selected.toList()),
                ),
                _ErrorBottomNav(
                  onHome: widget.onOpenHome ??
                      () => Navigator.of(context).maybePop(),
                  onCourse: widget.onOpenCourse,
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, this.active = false});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 9),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? const Color(0xFF3F7DF6) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: active ? const Color(0xFF3F7DF6) : const Color(0xFFF0E6DA),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: active ? Colors.white : const Color(0xFF5D5853),
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          Icon(
            Icons.expand_more,
            size: 14,
            color: active ? Colors.white : const Color(0xFF7A726A),
          ),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '统计总览',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '近 4 周',
                style: TextStyle(fontSize: 12, color: Color(0xFFA89F95)),
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 124,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '正确率趋势',
                      style: TextStyle(fontSize: 12, color: Color(0xFF7A726A)),
                    ),
                    Text(
                      '78%',
                      style: TextStyle(
                        color: Color(0xFF2FB98A),
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 8),
                    SizedBox(
                      height: 64,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _Bar(height: 32, color: Color(0xFFC9DBFB)),
                          _Bar(height: 36, color: Color(0xFFC9DBFB)),
                          _Bar(height: 40, color: Color(0xFFC9DBFB)),
                          _Bar(height: 46, color: Color(0xFF3F7DF6)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '错误类型分布',
                      style: TextStyle(fontSize: 12, color: Color(0xFF7A726A)),
                    ),
                    _DistRow(
                      label: '计算错误',
                      value: '42%',
                      width: 0.67,
                      color: Color(0xFFFF7A66),
                    ),
                    _DistRow(
                      label: '审题不清',
                      value: '28%',
                      width: 0.45,
                      color: Color(0xFFFFB23F),
                    ),
                    _DistRow(
                      label: '概念混淆',
                      value: '19%',
                      width: 0.30,
                      color: Color(0xFF8B6CF0),
                    ),
                    _DistRow(
                      label: '其他',
                      value: '11%',
                      width: 0.18,
                      color: Color(0xFFC9BFB3),
                    ),
                    SizedBox(height: 6),
                    Text(
                      '薄弱知识点 Top 2',
                      style: TextStyle(fontSize: 11, color: Color(0xFF7A726A)),
                    ),
                    _WeakRow(label: '1 万以内进位加法', count: '5 道'),
                    _WeakRow(label: '2 长度单位换算', count: '4 道'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.height, required this.color});

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}

class _DistRow extends StatelessWidget {
  const _DistRow({
    required this.label,
    required this.value,
    required this.width,
    required this.color,
  });

  final String label;
  final String value;
  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(
              label,
              style: const TextStyle(fontSize: 11, color: Color(0xFF5D5853)),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: width,
                minHeight: 6,
                backgroundColor: const Color(0xFFF3ECE3),
                color: color,
              ),
            ),
          ),
          SizedBox(
            width: 26,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 11, color: Color(0xFFA89F95)),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeakRow extends StatelessWidget {
  const _WeakRow({required this.label, required this.count});

  final String label;
  final String count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 11)),
          ),
          Text(
            count,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFFFF7A66),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.bg, required this.fg});

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _BatchBar extends StatelessWidget {
  const _BatchBar({
    required this.selectedCount,
    this.onAddToPlan,
    this.onEditTags,
    this.onExportPdf,
  });

  final int selectedCount;
  final VoidCallback? onAddToPlan;
  final VoidCallback? onEditTags;
  final VoidCallback? onExportPdf;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24785A3C),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(
            '已选 $selectedCount 道',
            style: const TextStyle(color: Color(0xFF7A726A), fontSize: 12),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: GestureDetector(
              onTap: onAddToPlan,
              child: Container(
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF3F7DF6),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Text(
                  '加入练习计划',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: GestureDetector(
              onTap: onEditTags,
              child: Container(
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF3F7DF6), width: 1.5),
                ),
                child: const Text(
                  '修改标签',
                  style: TextStyle(
                    color: Color(0xFF3F7DF6),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: GestureDetector(
              onTap: onExportPdf,
              child: Container(
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFFF7A66), width: 1.5),
                ),
                child: const Text(
                  '导出 PDF',
                  style: TextStyle(
                    color: Color(0xFFFF7A66),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBottomNav extends StatelessWidget {
  const _ErrorBottomNav({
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
