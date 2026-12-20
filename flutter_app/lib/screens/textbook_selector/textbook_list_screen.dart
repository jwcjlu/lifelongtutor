import 'package:flutter/material.dart';

import '../../models/gamification.dart';
import '../../models/student_profile.dart';
import '../../models/textbook.dart';

typedef ProfileLoader = Future<StudentProfile> Function();
typedef TextbookLoader = Future<List<Textbook>> Function();
typedef GamificationLoader = Future<GamificationState> Function();
typedef CheckInHandler = Future<GamificationState> Function();
typedef OpenTextbook = void Function(Textbook textbook);

class TextbookListScreen extends StatefulWidget {
  const TextbookListScreen({
    super.key,
    required this.loadProfile,
    required this.loadTextbooks,
    this.onOpenTextbook,
    this.onPickTeacher,
    this.onOpenPets,
    this.onOpenWordBook,
    this.onOpenArchive,
    this.onOpenExam,
    this.onOpenErrorBook,
    this.loadGamification,
    this.checkIn,
    this.teacherName,
  });

  final ProfileLoader loadProfile;
  final TextbookLoader loadTextbooks;
  final OpenTextbook? onOpenTextbook;
  final VoidCallback? onPickTeacher;
  final VoidCallback? onOpenPets;
  final VoidCallback? onOpenWordBook;
  final VoidCallback? onOpenArchive;
  final VoidCallback? onOpenExam;
  final VoidCallback? onOpenErrorBook;
  final GamificationLoader? loadGamification;
  final CheckInHandler? checkIn;
  final String? teacherName;

  @override
  State<TextbookListScreen> createState() => _TextbookListScreenState();
}

class _TextbookListScreenState extends State<TextbookListScreen> {
  late Future<_HomeData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_HomeData> _load() async {
    final profile = await widget.loadProfile();
    final textbooks = await widget.loadTextbooks();
    GamificationState? game;
    if (widget.loadGamification != null) {
      try {
        game = await widget.loadGamification!();
      } catch (_) {
        game = null;
      }
    }
    return _HomeData(profile: profile, textbooks: textbooks, game: game);
  }

  Future<void> _checkIn() async {
    final handler = widget.checkIn;
    if (handler == null) {
      return;
    }
    final updated = await handler();
    final current = await _future;
    setState(() {
      _future = Future.value(
        _HomeData(
          profile: current.profile,
          textbooks: current.textbooks,
          game: updated,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8EE),
      body: SafeArea(
        child: FutureBuilder<_HomeData>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    '暂时连不上学习服务器，请稍后再试。',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            final data = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              children: [
                Text(
                  '你好，${data.profile.nickname}！',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2F3A4A),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${data.profile.grade} 年级 · 今天想学哪本教材？',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF5B6775),
                  ),
                ),
                if (data.game != null) ...[
                  const SizedBox(height: 12),
                  Text('积分 ${data.game!.points} · 连续打卡 ${data.game!.streakDays} 天'),
                  if (widget.checkIn != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton(
                        onPressed: _checkIn,
                        child: const Text('今日打卡'),
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (widget.onPickTeacher != null)
                      OutlinedButton(
                        onPressed: widget.onPickTeacher,
                        child: Text(
                          widget.teacherName == null || widget.teacherName!.isEmpty
                              ? '选择老师'
                              : '当前老师：${widget.teacherName}',
                        ),
                      ),
                    if (widget.onOpenPets != null)
                      OutlinedButton(
                        onPressed: widget.onOpenPets,
                        child: const Text('我的宠物'),
                      ),
                    if (widget.onOpenWordBook != null)
                      OutlinedButton(
                        onPressed: widget.onOpenWordBook,
                        child: const Text('生词本'),
                      ),
                    if (widget.onOpenArchive != null)
                      OutlinedButton(
                        onPressed: widget.onOpenArchive,
                        child: const Text('学习档案'),
                      ),
                    if (widget.onOpenExam != null)
                      OutlinedButton(
                        onPressed: widget.onOpenExam,
                        child: const Text('试卷分析'),
                      ),
                    if (widget.onOpenErrorBook != null)
                      OutlinedButton(
                        onPressed: widget.onOpenErrorBook,
                        child: const Text('错题本'),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  '选择教材',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2F3A4A),
                  ),
                ),
                const SizedBox(height: 12),
                if (data.textbooks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: Text('还没有可用教材。'),
                  )
                else
                  ...data.textbooks.map(
                    (textbook) => _TextbookCard(
                      textbook,
                      onTap: widget.onOpenTextbook == null
                          ? null
                          : () => widget.onOpenTextbook!(textbook),
                    ),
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
  });

  final StudentProfile profile;
  final List<Textbook> textbooks;
  final GamificationState? game;
}

class _TextbookCard extends StatelessWidget {
  const _TextbookCard(this.textbook, {this.onTap});

  final Textbook textbook;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE8DCC8)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        title: Text(
          textbook.name,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            '${textbook.publisher} · ${textbook.units} 个单元 · ${textbook.knowledgePoints} 个知识点',
          ),
        ),
      ),
    );
  }
}
