import 'package:flutter/material.dart';

typedef QuestionBankLoader = Future<List<Map<String, dynamic>>> Function();
typedef QuestionBankSaver = Future<void> Function({
  required String questionText,
  required String correctAnswer,
});
typedef QuestionBankImporter = Future<void> Function();

class QuestionBankScreen extends StatefulWidget {
  const QuestionBankScreen({
    super.key,
    this.onOpenErrorBook,
    this.onOpenPlan,
    this.onOpenHome,
    this.onOpenCourse,
    this.onOpenExam,
    this.onOpenArchive,
    this.onOpenMine,
    this.loadQuestions,
    this.saveQuestion,
    this.importQuestions,
  });

  final VoidCallback? onOpenErrorBook;
  final VoidCallback? onOpenPlan;
  final VoidCallback? onOpenHome;
  final VoidCallback? onOpenCourse;
  final VoidCallback? onOpenExam;
  final VoidCallback? onOpenArchive;
  final VoidCallback? onOpenMine;
  final QuestionBankLoader? loadQuestions;
  final QuestionBankSaver? saveQuestion;
  final QuestionBankImporter? importQuestions;

  @override
  State<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends State<QuestionBankScreen> {
  final _questionController = TextEditingController(
    text: '一根绳子长 12 米，剪去 1/3，还剩多少米？',
  );
  final _answerController = TextEditingController(text: '8 米');
  final List<_BankItem> _items = [
    const _BankItem(
      preview: '一根绳子长 12 米，剪去 1/3…',
      tags: [
        _BankTag('家长导入', Color(0xFFFFF2D9), Color(0xFFE08E12)),
        _BankTag('分数初步', Color(0xFFE7F0FF), Color(0xFF3F7DF6)),
        _BankTag('中等', Color(0xFFDFF6EC), Color(0xFF219A72)),
      ],
    ),
    const _BankItem(
      preview: '小明有 48 颗糖，平均分给 6 人…',
      tags: [
        _BankTag('课外练习', Color(0xFFFFF2D9), Color(0xFFE08E12)),
        _BankTag('除法', Color(0xFFE7F0FF), Color(0xFF3F7DF6)),
        _BankTag('简单', Color(0xFFDFF6EC), Color(0xFF219A72)),
      ],
    ),
    const _BankItem(
      preview: '一个长方形周长 36 cm，长 12 cm…',
      tags: [
        _BankTag('家长导入', Color(0xFFFFF2D9), Color(0xFFE08E12)),
        _BankTag('周长', Color(0xFFE7F0FF), Color(0xFF3F7DF6)),
        _BankTag('较难', Color(0xFFEEE9FF), Color(0xFF8B6CF0)),
      ],
    ),
  ];

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final loader = widget.loadQuestions;
    if (loader == null) {
      return;
    }
    final items = await loader();
    if (!mounted || items.isEmpty) {
      return;
    }
    setState(() {
      _items
        ..clear()
        ..addAll(items.map(_fromPayload));
    });
  }

  _BankItem _fromPayload(Map<String, dynamic> payload) {
    final question = payload['question_text'] as String? ?? '';
    final tags = (payload['tags'] as List?)
            ?.map((item) => item.toString())
            .toList() ??
        const <String>[];
    return _BankItem(
      preview: question.length > 18 ? '${question.substring(0, 18)}…' : question,
      tags: [
        for (final tag in tags)
          _BankTag(tag, const Color(0xFFFFF2D9), const Color(0xFFE08E12)),
      ],
    );
  }

  Future<void> _save() async {
    final question = _questionController.text.trim();
    if (question.isEmpty) {
      return;
    }
    final saver = widget.saveQuestion;
    if (saver != null) {
      await saver(
        questionText: question,
        correctAnswer: _answerController.text.trim(),
      );
      await _reload();
      return;
    }
    setState(() {
      _items.insert(
        0,
        _BankItem(
          preview: question.length > 18 ? '${question.substring(0, 18)}…' : question,
          tags: const [
            _BankTag('家长导入', Color(0xFFFFF2D9), Color(0xFFE08E12)),
            _BankTag('中等', Color(0xFFDFF6EC), Color(0xFF219A72)),
          ],
        ),
      );
    });
  }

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
                          color: const Color(0xFFE7F0FF),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Text(
                          '题库 18 题',
                          style: TextStyle(
                            color: Color(0xFF3F7DF6),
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
                        _TabChip(
                          label: '错题本',
                          onTap: widget.onOpenErrorBook ??
                              () => Navigator.of(context).maybePop(),
                        ),
                        const _TabChip(label: '题库', active: true),
                        _TabChip(label: '练习计划', onTap: widget.onOpenPlan),
                        _TabChip(label: '标签管理', onTap: widget.onOpenPlan),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Row(
                    children: [
                      Expanded(
                        child: Text(
                          '导入新题',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '家长 / 老师可导入',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFFA89F95),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            final importer = widget.importQuestions;
                            if (importer == null) {
                              return;
                            }
                            await importer();
                            await _reload();
                          },
                          child: const _ImportCard(
                            icon: Icons.photo_camera_outlined,
                            iconBg: Color(0xFFFFE9E4),
                            iconColor: Color(0xFFFF7A66),
                            title: '拍照 / PDF\n批量导入',
                            subtitle: '更用试卷解析流水线',
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _ImportCard(
                          icon: Icons.edit_outlined,
                          iconBg: Color(0xFFE7F0FF),
                          iconColor: Color(0xFF3F7DF6),
                          title: '手动录入新题',
                          subtitle: '题目 + 答案 + 标签\n适合少量补充题',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Expanded(
                              child: Text(
                                '手动录入',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            _Pill(
                              label: '轻量表单',
                              bg: Color(0xFFDFF6EC),
                              fg: Color(0xFF219A72),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          '题目内容',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF7A726A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        _Input(controller: _questionController),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    '标准答案',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF7A726A),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  _Input(controller: _answerController),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              flex: 13,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '选择标签',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF7A726A),
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      _Pill(
                                        label: '家长导入',
                                        bg: Color(0xFFFFF2D9),
                                        fg: Color(0xFFE08E12),
                                      ),
                                      _Pill(
                                        label: '中等',
                                        bg: Color(0xFFDFF6EC),
                                        fg: Color(0xFF219A72),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Container(
                              height: 36,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: const Color(0xFFF0E6DA),
                                  width: 1.5,
                                ),
                              ),
                              child: const Text(
                                '＋ 添加标签',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF7A726A),
                                ),
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: _save,
                              child: Container(
                                height: 36,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 18),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3F7DF6),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: const Text(
                                  '保存到题库',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      Expanded(
                        child: Text(
                          '已导入题库',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '筛选 ▾',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF7A726A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ..._items.map(
                    (item) => Container(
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
                              Expanded(
                                child: Text(
                                  item.preview,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const _Pill(
                                label: '未作答',
                                bg: Color(0xFFF3ECE3),
                                fg: Color(0xFFA89F95),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    for (final tag in item.tags)
                                      _Pill(
                                        label: tag.label,
                                        bg: tag.bg,
                                        fg: tag.fg,
                                      ),
                                  ],
                                ),
                              ),
                              Container(
                                height: 30,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: const Color(0xFF3F7DF6),
                                    width: 1.5,
                                  ),
                                ),
                                child: const Text(
                                  '分配到练习计划',
                                  style: TextStyle(
                                    color: Color(0xFF3F7DF6),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _BankBottomNav(
              onHome: widget.onOpenHome ?? () => Navigator.of(context).maybePop(),
              onCourse: widget.onOpenCourse,
              onExam: widget.onOpenExam,
              onArchive: widget.onOpenArchive,
              onMine: widget.onOpenMine,
            ),
          ],
        ),
      ),
    );
  }
}

class _BankItem {
  const _BankItem({required this.preview, required this.tags});

  final String preview;
  final List<_BankTag> tags;
}

class _BankTag {
  const _BankTag(this.label, this.bg, this.fg);

  final String label;
  final Color bg;
  final Color fg;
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

class _ImportCard extends StatelessWidget {
  const _ImportCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFFA89F95),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _Input extends StatelessWidget {
  const _Input({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFFFF8F0),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFF0E6DA), width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFF0E6DA), width: 1.5),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.bg, required this.fg});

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

class _BankBottomNav extends StatelessWidget {
  const _BankBottomNav({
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
