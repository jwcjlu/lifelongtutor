import 'package:flutter/material.dart';

import '../../models/word_entry.dart';
import 'flashcard_screen.dart';
import 'listening_screen.dart';
import 'pronunciation_screen.dart';
import 'reading_screen.dart';

typedef WordLoader = Future<List<WordEntry>> Function();
typedef WordPracticer = Future<WordEntry> Function(String wordId);

class WordBookScreen extends StatefulWidget {
  const WordBookScreen({
    super.key,
    required this.loadWords,
    required this.practiceWord,
    this.onOpenHome,
    this.onOpenCourse,
    this.onOpenExam,
    this.onOpenArchive,
    this.onOpenMine,
    this.onOpenPets,
    this.onSpeak,
    this.onListen,
  });

  final WordLoader loadWords;
  final WordPracticer practiceWord;
  final VoidCallback? onOpenHome;
  final VoidCallback? onOpenCourse;
  final VoidCallback? onOpenExam;
  final VoidCallback? onOpenArchive;
  final VoidCallback? onOpenMine;
  final VoidCallback? onOpenPets;
  final Future<void> Function(String text)? onSpeak;
  final Future<String> Function()? onListen;

  @override
  State<WordBookScreen> createState() => _WordBookScreenState();
}

class _WordBookScreenState extends State<WordBookScreen> {
  late Future<List<WordEntry>> _future;
  List<WordEntry> _words = const [];
  String _lang = '语文';

  static const _pinyin = {
    '认真': 'rèn zhēn',
    '勇敢': 'yǒng gǎn',
    '温暖': 'wēn nuǎn',
    '观察': 'guān chá',
    '快乐': 'kuài lè',
  };

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<WordEntry>> _load() async {
    final words = await widget.loadWords();
    _words = words;
    return words;
  }

  Future<void> _openReading() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReadingScreen(
          onSpeak: widget.onSpeak,
          onListen: widget.onListen,
        ),
      ),
    );
  }

  Future<void> _openListening() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListeningScreen(onSpeak: widget.onSpeak),
      ),
    );
  }

  Future<void> _openPronunciation() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PronunciationScreen(
          onSpeak: widget.onSpeak,
          onListen: widget.onListen,
        ),
      ),
    );
  }

  Future<void> _openPractice(WordEntry word) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FlashcardScreen(
          word: word,
          practiceWord: widget.practiceWord,
          onSpeak: widget.onSpeak,
        ),
      ),
    );
    final words = await widget.loadWords();
    if (!mounted) {
      return;
    }
    setState(() {
      _words = words;
      _future = Future.value(words);
    });
  }

  String _stageLabel(String stage) {
    switch (stage) {
      case 'learning':
        return '背诵中';
      case 'review':
        return '短期记忆';
      case 'consolidating':
        return '巩固中';
      case 'mastered':
        return '已掌握';
      default:
        return '新词';
    }
  }

  Color _stageBg(String stage) {
    switch (stage) {
      case 'learning':
        return const Color(0xFFE7F0FF);
      case 'review':
        return const Color(0xFFFFF2D9);
      case 'consolidating':
        return const Color(0xFFEEE9FF);
      case 'mastered':
        return const Color(0xFFDFF6EC);
      default:
        return const Color(0xFFF3ECE3);
    }
  }

  Color _stageFg(String stage) {
    switch (stage) {
      case 'learning':
        return const Color(0xFF3F7DF6);
      case 'review':
        return const Color(0xFFE08E12);
      case 'consolidating':
        return const Color(0xFF8B6CF0);
      case 'mastered':
        return const Color(0xFF219A72);
      default:
        return const Color(0xFFA89F95);
    }
  }

  String _nextReview(String stage) {
    switch (stage) {
      case 'review':
        return '下次 明天';
      case 'consolidating':
        return '下次 3 天后';
      case 'mastered':
        return '下次 30 天后';
      default:
        return '下次 今天';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<List<WordEntry>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const Center(child: Text('生词本加载失败。'));
            }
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
                              '语言学习',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3ECE3),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              children: [
                                _LangChip(
                                  label: '语文',
                                  active: _lang == '语文',
                                  onTap: () => setState(() => _lang = '语文'),
                                ),
                                _LangChip(
                                  label: '英语',
                                  active: _lang == '英语',
                                  onTap: () => setState(() => _lang = '英语'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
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
                                    '词汇掌握',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF7A726A),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Text(
                                        '已掌握',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        _lang == '英语' ? '36/80' : '43/60',
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF2FB98A),
                                        ),
                                      ),
                                      const Text(
                                        ' 词',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(99),
                                          child: LinearProgressIndicator(
                                            value: _lang == '英语' ? 0.45 : 0.72,
                                            minHeight: 8,
                                            backgroundColor:
                                                const Color(0xFFF3ECE3),
                                            color: const Color(0xFF2FB98A),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        _lang == '英语' ? '45%' : '72%',
                                        style: const TextStyle(
                                          color: Color(0xFF2FB98A),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              width: 76,
                              height: 76,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF2D9),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '12',
                                    style: TextStyle(
                                      fontSize: 30,
                                      height: 1,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFFE08E12),
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    '今日待复习',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFFE08E12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            const Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '今日每日练习',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                _Pill(
                                  label: '约 10 分钟',
                                  bg: Color(0xFFE7F0FF),
                                  fg: Color(0xFF3F7DF6),
                                ),
                              ],
                            ),
                            const _PracticeRow(
                              icon: Icons.style_outlined,
                              bg: Color(0xFFE7F0FF),
                              color: Color(0xFF3F7DF6),
                              title: '闪卡复习',
                              count: '× 8 词',
                              subject: '语文 · 英语',
                            ),
                            const _PracticeRow(
                              icon: Icons.volume_up_outlined,
                              bg: Color(0xFFFFF2D9),
                              color: Color(0xFFE08E12),
                              title: '听写练习',
                              count: '× 4 词',
                              subject: '语文 · 英语',
                            ),
                            _PracticeRow(
                              icon: Icons.mic_none,
                              bg: const Color(0xFFFFE9E4),
                              color: const Color(0xFFFF7A66),
                              title: '发音评测',
                              count: '× 3 词',
                              subject: '英语',
                              onTap: _openPronunciation,
                            ),
                            _PracticeRow(
                              icon: Icons.edit_outlined,
                              bg: const Color(0xFFEEE9FF),
                              color: const Color(0xFF8B6CF0),
                              title: '语境运用',
                              count: '× 2 词',
                              subject: '语文',
                              last: true,
                              onTap: _openPronunciation,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: _words.isEmpty
                                        ? null
                                        : () => _openPractice(_words.first),
                                    child: Container(
                                      height: 48,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF3F7DF6),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Text(
                                        '开始今日练习',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                GestureDetector(
                                  onTap: widget.onOpenPets,
                                  child: const Row(
                                    children: [
                                      Icon(
                                        Icons.pets,
                                        color: Color(0xFFFF7A66),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        '完成后宠物\n获得奖励 +5',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFFFF7A66),
                                          height: 1.3,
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
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _lang == '英语' ? '单词本 · Unit 1' : '生词本 · 三上第一课',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: _openListening,
                            child: const _Pill(
                              label: '听力训练 ›',
                              bg: Color(0xFFE7F0FF),
                              fg: Color(0xFF3F7DF6),
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: _openReading,
                            child: const _Pill(
                              label: '朗读背诵 ›',
                              bg: Color(0xFFFFE9E4),
                              fg: Color(0xFFFF7A66),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (_words.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: Text('还没有生词。')),
                        )
                      else
                        ..._words.map((word) {
                          return GestureDetector(
                            onTap: () => _openPractice(word),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.fromLTRB(14, 11, 10, 11),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.baseline,
                                          textBaseline: TextBaseline.alphabetic,
                                          children: [
                                            Text(
                                              word.word,
                                              style: const TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            if (_pinyin[word.word] != null) ...[
                                              const SizedBox(width: 8),
                                              Text(
                                                _pinyin[word.word]!,
                                                style: const TextStyle(
                                                  color: Color(0xFF3F7DF6),
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        if (word.definition.isNotEmpty) ...[
                                          const SizedBox(height: 3),
                                          Text(
                                            word.definition,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF7A726A),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      _Pill(
                                        label: _stageLabel(word.memoryStage),
                                        bg: _stageBg(word.memoryStage),
                                        fg: _stageFg(word.memoryStage),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _nextReview(word.memoryStage),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFFA89F95),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: Color(0xFFC9BFB3),
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
                _LangBottomNav(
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

class _LangChip extends StatelessWidget {
  const _LangChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: active ? const Color(0xFFFF7A66) : const Color(0xFF7A726A),
          ),
        ),
      ),
    );
  }
}

class _PracticeRow extends StatelessWidget {
  const _PracticeRow({
    required this.icon,
    required this.bg,
    required this.color,
    required this.title,
    required this.count,
    required this.subject,
    this.last = false,
    this.onTap,
  });

  final IconData icon;
  final Color bg;
  final Color color;
  final String title;
  final String count;
  final String subject;
  final bool last;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: Color(0xFFF0E6DA))),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 8),
          Text(
            count,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          Text(
            subject,
            style: const TextStyle(fontSize: 12, color: Color(0xFFA89F95)),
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

class _LangBottomNav extends StatelessWidget {
  const _LangBottomNav({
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
