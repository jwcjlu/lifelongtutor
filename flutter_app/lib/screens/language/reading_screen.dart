import 'package:flutter/material.dart';

class ReadingScreen extends StatelessWidget {
  const ReadingScreen({
    super.key,
    this.onOpenHome,
    this.onOpenCourse,
    this.onOpenExam,
    this.onOpenArchive,
    this.onOpenMine,
    this.onSpeak,
    this.onListen,
  });

  final VoidCallback? onOpenHome;
  final VoidCallback? onOpenCourse;
  final VoidCallback? onOpenExam;
  final VoidCallback? onOpenArchive;
  final VoidCallback? onOpenMine;
  final Future<void> Function(String text)? onSpeak;
  final Future<String> Function()? onListen;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                  ),
                  const Expanded(
                    child: Text(
                      '语文专项训练',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.menu_book_outlined,
                              color: Color(0xFFFF7A66),
                              size: 18,
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '课文朗读评测',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            _Pill(
                              label: '三上 · 第一课',
                              bg: Color(0xFFFFE9E4),
                              fg: Color(0xFFFF7A66),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          '课本原文',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF7A726A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8F0),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text.rich(
                            TextSpan(
                              text: '春天来了，小草从地里',
                              style: TextStyle(fontSize: 17),
                              children: [
                                TextSpan(
                                  text: '钻',
                                  style: TextStyle(
                                    color: Color(0xFF2FB98A),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                TextSpan(text: '出来。'),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: onSpeak == null
                                    ? null
                                    : () => onSpeak!(
                                          '春天来了，小草从地里钻出来。',
                                        ),
                                child: Container(
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: const Color(0xFF3F7DF6),
                                    width: 2,
                                  ),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.volume_up_outlined,
                                      color: Color(0xFF3F7DF6),
                                      size: 18,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'TTS 范读',
                                      style: TextStyle(
                                        color: Color(0xFF3F7DF6),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: GestureDetector(
                                onTap: onListen == null ? null : () => onListen!(),
                                child: Container(
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF7A66),
                                  borderRadius: BorderRadius.circular(22),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.mic, color: Colors.white, size: 18),
                                    SizedBox(width: 6),
                                    Text(
                                      '跟读录音',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          '你的朗读',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF7A726A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF9F5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFF6E3D8)),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text.rich(
                                TextSpan(
                                  text: '春天来了，小草从地里',
                                  style: TextStyle(fontSize: 17),
                                  children: [
                                    TextSpan(
                                      text: '长',
                                      style: TextStyle(
                                        color: Color(0xFFFF7A66),
                                        fontWeight: FontWeight.w800,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                    TextSpan(text: '出来。'),
                                  ],
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                '✗ 钻 → 长（读错字）',
                                style: TextStyle(
                                  color: Color(0xFFFF7A66),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.fromLTRB(12, 7, 12, 7),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDFF6EC),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                '朗读成绩单',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF219A72),
                                ),
                              ),
                              Text(
                                '准确率',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF7A726A),
                                ),
                              ),
                              Text(
                                '95%',
                                style: TextStyle(
                                  color: Color(0xFF219A72),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                '流畅度',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF7A726A),
                                ),
                              ),
                              Text(
                                '正常',
                                style: TextStyle(
                                  color: Color(0xFF219A72),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                '较上次 +3%',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF219A72),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.menu_book_outlined,
                              color: Color(0xFF8B6CF0),
                              size: 18,
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '古诗文背诵检查',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              '按教材课次',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFFA89F95),
                              ),
                            ),
                          ],
                        ),
                        const _PoemRow(
                          title: '《山行》',
                          lesson: '三年级上 · 第 4 课',
                          status: '已背熟',
                          bg: Color(0xFFDFF6EC),
                          fg: Color(0xFF219A72),
                        ),
                        const _PoemRow(
                          title: '《赠刘景文》',
                          lesson: '三年级上 · 第 8 课',
                          status: '待复习',
                          bg: Color(0xFFFFF2D9),
                          fg: Color(0xFFE08E12),
                        ),
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(top: 10),
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEEE9FF),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '背诵检测 · 《赠刘景文》',
                                style: TextStyle(
                                  color: Color(0xFF8B6CF0),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(height: 8),
                              Row(
                                children: [
                                  Text(
                                    '上句',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF7A726A),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    '荷尽已无擎雨盖，',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              Row(
                                children: [
                                  Text(
                                    '请背出',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF7A726A),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(10),
                                        ),
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.fromLTRB(
                                          12,
                                          7,
                                          12,
                                          7,
                                        ),
                                        child: Text(
                                          '菊残犹有傲霜枝。',
                                          style: TextStyle(
                                            color: Color(0xFF219A72),
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Icon(
                                    Icons.check,
                                    color: Color(0xFF2FB98A),
                                    size: 18,
                                  ),
                                ],
                              ),
                              SizedBox(height: 12),
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: onListen == null
                                        ? null
                                        : () => onListen!(),
                                    child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Color(0xFF8B6CF0),
                                      shape: BoxShape.circle,
                                    ),
                                    child: SizedBox(
                                      width: 52,
                                      height: 52,
                                      child: Icon(
                                        Icons.mic,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                    ),
                                  ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '按住语音背下句',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          '自动比对原文 · 背错加入待复习',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF7A726A),
                                          ),
                                        ),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: Text(
                                            '比对结果：正确 ✓',
                                            style: TextStyle(
                                              color: Color(0xFF219A72),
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
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _ReadingBottomNav(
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

class _PoemRow extends StatelessWidget {
  const _PoemRow({
    required this.title,
    required this.lesson,
    required this.status,
    required this.bg,
    required this.fg,
  });

  final String title;
  final String lesson;
  final String status;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF0E6DA))),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              lesson,
              style: const TextStyle(fontSize: 12, color: Color(0xFF7A726A)),
            ),
          ),
          _Pill(label: status, bg: bg, fg: fg),
        ],
      ),
    );
  }
}

class _ReadingBottomNav extends StatelessWidget {
  const _ReadingBottomNav({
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
