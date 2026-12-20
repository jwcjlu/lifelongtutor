import 'package:flutter/material.dart';

import '../../models/gamification.dart';
import '../../models/pet.dart';
import '../../models/student_profile.dart';
import '../../models/textbook.dart';
import 'textbook_switch_sheet.dart';

typedef ProfileLoader = Future<StudentProfile> Function();
typedef TextbookLoader = Future<List<Textbook>> Function();
typedef GamificationLoader = Future<GamificationState> Function();
typedef PetLoader = Future<PetCollection> Function();

class LearningHomeScreen extends StatefulWidget {
  const LearningHomeScreen({
    super.key,
    required this.loadProfile,
    required this.loadTextbooks,
    this.loadGamification,
    this.loadPets,
    this.teacherName,
    this.onPickTeacher,
    this.onContinueLearning,
    this.onOpenPets,
    this.onOpenExam,
    this.onOpenErrorBook,
    this.onOpenWordBook,
    this.onOpenArchive,
    this.onOpenCourse,
    this.onOpenMine,
    this.onSwitchTextbook,
  });

  final ProfileLoader loadProfile;
  final TextbookLoader loadTextbooks;
  final GamificationLoader? loadGamification;
  final PetLoader? loadPets;
  final String? teacherName;
  final VoidCallback? onPickTeacher;
  final VoidCallback? onContinueLearning;
  final VoidCallback? onOpenPets;
  final VoidCallback? onOpenExam;
  final VoidCallback? onOpenErrorBook;
  final VoidCallback? onOpenWordBook;
  final VoidCallback? onOpenArchive;
  final VoidCallback? onOpenCourse;
  final VoidCallback? onOpenMine;
  final VoidCallback? onSwitchTextbook;

  @override
  State<LearningHomeScreen> createState() => _LearningHomeScreenState();
}

class _LearningHomeScreenState extends State<LearningHomeScreen> {
  static const _bg = Color(0xFFFFF8F0);
  static const _blue = Color(0xFF3F7DF6);
  static const _ink = Color(0xFF2E2A26);
  static const _sub = Color(0xFF7A726A);
  static const _faint = Color(0xFFA89F95);
  static const _coral = Color(0xFFFF7A66);

  late Future<_HomeData> _future;
  String? _selectedTextbookId;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<void> _openSwitchSheet(_HomeData data) async {
    final current = _activeBook(data);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return TextbookSwitchSheet(
          textbooks: data.textbooks,
          enrolled: data.profile.enrolledTextbooks,
          activeTextbookId: current?.id,
          onPicked: (book) {
            Navigator.of(sheetContext).pop();
            setState(() => _selectedTextbookId = book.id);
          },
          onAddTextbook: () {
            Navigator.of(sheetContext).pop();
            widget.onSwitchTextbook?.call();
          },
        );
      },
    );
  }

  Future<_HomeData> _load() async {
    final profile = await widget.loadProfile();
    final textbooks = await widget.loadTextbooks();
    GamificationState? game;
    PetCollection? pets;
    if (widget.loadGamification != null) {
      try {
        game = await widget.loadGamification!();
      } catch (_) {
        game = null;
      }
    }
    if (widget.loadPets != null) {
      try {
        pets = await widget.loadPets!();
      } catch (_) {
        pets = null;
      }
    }
    return _HomeData(
      profile: profile,
      textbooks: textbooks,
      game: game,
      pets: pets,
    );
  }

  Textbook? _activeBook(_HomeData data) {
    final activeId = _selectedTextbookId ?? data.profile.activeTextbookId;
    if (activeId != null) {
      for (final book in data.textbooks) {
        if (book.id == activeId) {
          return book;
        }
      }
    }
    if (data.profile.enrolledTextbooks.isNotEmpty) {
      final enrolledId = data.profile.enrolledTextbooks.first.textbookId;
      for (final book in data.textbooks) {
        if (book.id == enrolledId) {
          return book;
        }
      }
    }
    return data.textbooks.isEmpty ? null : data.textbooks.first;
  }

  StudentTextbook? _progress(_HomeData data, Textbook? book) {
    if (book == null) {
      return null;
    }
    for (final item in data.profile.enrolledTextbooks) {
      if (item.textbookId == book.id) {
        return item;
      }
    }
    return null;
  }

  String _bookChip(Textbook? book) {
    if (book == null) {
      return '选择教材';
    }
    return book.name;
  }

  String _speciesLabel(Pet pet) {
    switch (pet.species) {
      case 'dragon':
        return '数学龙';
      case 'cat':
        return '语文猫';
      case 'parrot':
        return '英语鹦鹉';
      default:
        return pet.species;
    }
  }

  String _subjectProgress(_HomeData data, String subject) {
    Textbook? book;
    for (final item in data.textbooks) {
      if (item.subject == subject) {
        book = item;
        break;
      }
    }
    final progress = _progress(data, book);
    if (progress == null || progress.totalKps == 0) {
      if (subject == 'math' && data.profile.enrolledTextbooks.isNotEmpty) {
        final mastery = data.profile.enrolledTextbooks.first.overallMastery;
        if (mastery > 0) {
          return '${(mastery * 100).round()}%';
        }
      }
      return '未开始';
    }
    return '${(progress.overallMastery * 100).round()}%';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<_HomeData>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || snapshot.data == null) {
              return const Center(child: Text('暂时连不上学习服务器，请稍后再试。'));
            }
            final data = snapshot.data!;
            final book = _activeBook(data);
            final progress = _progress(data, book);
            final mastery = progress?.overallMastery ?? 0;
            final percent = (mastery * 100).round();
            final teacher = (widget.teacherName == null ||
                    widget.teacherName!.isEmpty)
                ? '李老师'
                : widget.teacherName!;
            final pets = data.pets?.pets.values.toList() ?? const <Pet>[];
            final food = data.pets?.petFood ?? 0;
            final streak = data.game?.streakDays ?? 0;
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '下午好，${data.profile.nickname}！',
                                  style: const TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                    color: _ink,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                GestureDetector(
                                  key: const Key('home-current-book'),
                                  onTap: () => _openSwitchSheet(data),
                                  child: Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          _bookChip(book),
                                          style: const TextStyle(
                                            color: _sub,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.keyboard_arrow_down,
                                        size: 16,
                                        color: _sub,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(top: 4),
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
                                const Icon(
                                  Icons.local_fire_department,
                                  size: 18,
                                  color: _coral,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '连续 $streak 天',
                                  style: const TextStyle(
                                    color: _coral,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      GestureDetector(
                        onTap: widget.onPickTeacher,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFEAF2FF), Color(0xFFE7F0FF)],
                            ),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFD6E6FF),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: const Text('👩‍🏫', style: TextStyle(fontSize: 32)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      teacher,
                                      style: const TextStyle(
                                        color: _blue,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '你好，${data.profile.nickname}！今天我们继续学习吧！',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        height: 1.55,
                                        fontWeight: FontWeight.w500,
                                        color: _ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.volume_up, size: 16, color: _blue),
                                    SizedBox(width: 3),
                                    Text(
                                      '听',
                                      style: TextStyle(
                                        color: _blue,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: widget.onContinueLearning,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      '继续学习',
                                      style: TextStyle(
                                        color: _faint,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      book == null
                                          ? '先选一本教材开始学习'
                                          : '继续学习 · ${book.name}',
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        color: _ink,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      book?.name ?? '',
                                      style: const TextStyle(
                                        color: _faint,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(99),
                                            child: LinearProgressIndicator(
                                              value: mastery.clamp(0, 1),
                                              minHeight: 8,
                                              backgroundColor:
                                                  const Color(0xFFF3ECE3),
                                              color: _blue,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          '$percent%',
                                          style: const TextStyle(
                                            color: _blue,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: _blue,
                                  borderRadius: BorderRadius.circular(22),
                                ),
                                child: const Icon(
                                  Icons.play_arrow,
                                  color: Colors.white,
                                  size: 34,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              '我的学习伙伴',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: _ink,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: widget.onOpenPets,
                            child: Text(
                              '食物 × $food',
                              style: const TextStyle(
                                color: Color(0xFFE08E12),
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (pets.isEmpty)
                        GestureDetector(
                          onTap: widget.onOpenPets,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text('还没有宠物，去领养一只学习伙伴吧'),
                          ),
                        )
                      else
                        Row(
                          children: [
                            for (var i = 0; i < pets.length; i++) ...[
                              if (i > 0) const SizedBox(width: 10),
                              Expanded(
                                child: GestureDetector(
                                  onTap: widget.onOpenPets,
                                  child: Container(
                                    padding: const EdgeInsets.fromLTRB(
                                      8,
                                      10,
                                      8,
                                      10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 64,
                                          height: 64,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFFFF6EC),
                                            shape: BoxShape.circle,
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            pets[i].name.isEmpty
                                                ? '宠'
                                                : pets[i].name.substring(0, 1),
                                            style: const TextStyle(fontSize: 22),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '${pets[i].name} · Lv.${pets[i].level}',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(99),
                                          child: LinearProgressIndicator(
                                            value: (pets[i].happiness / 100)
                                                .clamp(0, 1),
                                            minHeight: 6,
                                            backgroundColor:
                                                const Color(0xFFF3ECE3),
                                            color: const Color(0xFFFFB23F),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _speciesLabel(pets[i]),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: _faint,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      const SizedBox(height: 18),
                      const Row(
                        children: [
                          Expanded(
                            child: Text(
                              '待完成',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: _ink,
                              ),
                            ),
                          ),
                          Text(
                            '来自巩固计划',
                            style: TextStyle(color: _faint, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _TodoTile(
                        color: const Color(0xFFFF8A7A),
                        title: '重新学习：万以内进位加法',
                        subtitle: '约 10 分钟 · 优先',
                        onTap: widget.onOpenExam,
                      ),
                      _TodoTile(
                        color: const Color(0xFFFFB23F),
                        title: '今日复习：认识秒',
                        subtitle: '间隔复习 · 5 分钟',
                        onTap: widget.onContinueLearning,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '我的学科',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _SubjectChip(
                            label: '数学',
                            value: _subjectProgress(data, 'math'),
                            background: const Color(0xFFEAF2FF),
                            foreground: _blue,
                            onTap: widget.onOpenCourse,
                          ),
                          const SizedBox(width: 8),
                          _SubjectChip(
                            label: '语文',
                            value: _subjectProgress(data, 'chinese'),
                            background: const Color(0xFFFFEEEA),
                            foreground: _coral,
                            onTap: widget.onOpenWordBook,
                          ),
                          const SizedBox(width: 8),
                          _SubjectChip(
                            label: '英语',
                            value: _subjectProgress(data, 'english'),
                            background: const Color(0xFFF1ECFF),
                            foreground: const Color(0xFF8B6CF0),
                            onTap: widget.onOpenWordBook,
                          ),
                          const SizedBox(width: 8),
                          _SubjectChip(
                            label: '科学',
                            value: _subjectProgress(data, 'science'),
                            background: const Color(0xFFE7F8F1),
                            foreground: const Color(0xFF2FB98A),
                            onTap: widget.onOpenCourse,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: widget.onOpenErrorBook,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _sub,
                                side: const BorderSide(
                                  color: Color(0xFFE3D6C6),
                                  style: BorderStyle.solid,
                                ),
                              ),
                              child: const Text('📕 错题管理 ›'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: widget.onOpenWordBook,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _sub,
                                side: const BorderSide(
                                  color: Color(0xFFE3D6C6),
                                ),
                              ),
                              child: const Text('🔤 语言学习 ›'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _BottomNav(
                  onHome: () {},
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

class _HomeData {
  const _HomeData({
    required this.profile,
    required this.textbooks,
    this.game,
    this.pets,
  });

  final StudentProfile profile;
  final List<Textbook> textbooks;
  final GamificationState? game;
  final PetCollection? pets;
}

class _TodoTile extends StatelessWidget {
  const _TodoTile({
    required this.color,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFF7A726A),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Color(0xFFA89F95)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SubjectChip extends StatelessWidget {
  const _SubjectChip({
    required this.label,
    required this.value,
    required this.background,
    required this.foreground,
    this.onTap,
  });

  final String label;
  final String value;
  final Color background;
  final Color foreground;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: foreground,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: foreground.withValues(alpha: 0.85),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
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
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0D785A3C),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _NavItem(
              icon: Icons.home_outlined,
              label: '首页',
              active: true,
              onTap: onHome,
            ),
            _NavItem(
              icon: Icons.menu_book_outlined,
              label: '课程',
              onTap: onCourse,
            ),
            Expanded(
              child: GestureDetector(
                onTap: onExam,
                child: Column(
                  children: [
                    Transform.translate(
                      offset: const Offset(0, -18),
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF7A66),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x66FF7A66),
                              blurRadius: 18,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.photo_camera,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Text(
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
