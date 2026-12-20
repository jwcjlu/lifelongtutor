import 'package:flutter/material.dart';

import '../../models/student_profile.dart';
import '../../models/textbook.dart';

typedef ProfileLoader = Future<StudentProfile> Function();
typedef TextbookLoader = Future<List<Textbook>> Function();

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.loadProfile,
    required this.loadTextbooks,
    this.teacherName = '李老师',
    this.onOpenTeacher,
    this.onSwitchTextbook,
    this.onOpenConsent,
    this.onOpenHome,
    this.onOpenCourse,
    this.onOpenExam,
    this.onOpenArchive,
  });

  final ProfileLoader loadProfile;
  final TextbookLoader loadTextbooks;
  final String teacherName;
  final VoidCallback? onOpenTeacher;
  final VoidCallback? onSwitchTextbook;
  final VoidCallback? onOpenConsent;
  final VoidCallback? onOpenHome;
  final VoidCallback? onOpenCourse;
  final VoidCallback? onOpenExam;
  final VoidCallback? onOpenArchive;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Future<_SettingsData> _future;
  bool _readAloud = true;
  bool _holdToTalk = true;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_SettingsData> _load() async {
    final profile = await widget.loadProfile();
    final textbooks = await widget.loadTextbooks();
    return _SettingsData(profile: profile, textbooks: textbooks);
  }

  String _gradeLabel(int grade) {
    const labels = ['一年级', '二年级', '三年级', '四年级', '五年级', '六年级'];
    if (grade >= 1 && grade <= labels.length) {
      return labels[grade - 1];
    }
    return '$grade年级';
  }

  Color _subjectColor(String subject) {
    switch (subject) {
      case 'chinese':
        return const Color(0xFFFF7A66);
      case 'english':
        return const Color(0xFF8B6CF0);
      default:
        return const Color(0xFF3F7DF6);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<_SettingsData>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || snapshot.data == null) {
              return const Center(child: Text('设置加载失败。'));
            }
            final data = snapshot.data!;
            final profile = data.profile;
            final byId = {
              for (final textbook in data.textbooks) textbook.id: textbook,
            };
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      const Text(
                        '我的',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFE3D3),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                profile.nickname.isEmpty
                                    ? '明'
                                    : profile.nickname.substring(
                                        profile.nickname.length - 1,
                                      ),
                                style: const TextStyle(
                                  color: Color(0xFFFF7A66),
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile.nickname,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${_gradeLabel(profile.grade)} · 账号由家长管理',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF7A726A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.edit_outlined,
                              color: Color(0xFF7A726A),
                            ),
                          ],
                        ),
                      ),
                      const _SectionLabel('教材管理'),
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          children: [
                            for (final enrolled in profile.enrolledTextbooks)
                              _TextbookRow(
                                name: byId[enrolled.textbookId]?.name ??
                                    enrolled.textbookId,
                                color: _subjectColor(
                                  byId[enrolled.textbookId]?.subject ?? 'math',
                                ),
                                progress: enrolled.textbookId ==
                                        profile.activeTextbookId
                                    ? '当前教材 · ${(enrolled.overallMastery * 100).round()}%'
                                    : '${(enrolled.overallMastery * 100).round()}%',
                                current: enrolled.textbookId ==
                                    profile.activeTextbookId,
                              ),
                            GestureDetector(
                              onTap: widget.onSwitchTextbook,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    '＋ 添加或切换教材',
                                    style: TextStyle(
                                      color: Color(0xFF3F7DF6),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const _SectionLabel('学习时长（家长设置）'),
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.schedule,
                                  size: 18,
                                  color: Color(0xFFE08E12),
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '每天最多学习',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  '40 分钟',
                                  style: TextStyle(
                                    color: Color(0xFFE08E12),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: const LinearProgressIndicator(
                                value: 0.5,
                                minHeight: 8,
                                backgroundColor: Color(0xFFF3ECE3),
                                color: Color(0xFFFFB23F),
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '到时间会温柔提醒休息，保护眼睛',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF7A726A),
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.lock_outline,
                                  size: 14,
                                  color: Color(0xFFA89F95),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const _SectionLabel('语音设置'),
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          children: [
                            _SwitchRow(
                              label: '老师语音朗读',
                              value: _readAloud,
                              onChanged: (value) =>
                                  setState(() => _readAloud = value),
                            ),
                            const Divider(height: 1, color: Color(0xFFF0E6DA)),
                            _SwitchRow(
                              label: '按住说话',
                              value: _holdToTalk,
                              onChanged: (value) =>
                                  setState(() => _holdToTalk = value),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _AuthRow(
                        icon: Icons.shield_outlined,
                        iconColor: const Color(0xFF2FB98A),
                        title: '家长授权与隐私',
                        trailing: '已授权',
                        trailingColor: const Color(0xFF219A72),
                        onTap: widget.onOpenConsent,
                      ),
                      const SizedBox(height: 10),
                      _AuthRow(
                        icon: Icons.face_outlined,
                        iconColor: const Color(0xFF3F7DF6),
                        title: '我的 AI 老师',
                        trailing: widget.teacherName,
                        trailingColor: const Color(0xFF7A726A),
                        onTap: widget.onOpenTeacher,
                      ),
                    ],
                  ),
                ),
                _SettingsBottomNav(
                  onHome: widget.onOpenHome ??
                      () => Navigator.of(context).maybePop(),
                  onCourse: widget.onOpenCourse,
                  onExam: widget.onOpenExam,
                  onArchive: widget.onOpenArchive,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SettingsData {
  const _SettingsData({required this.profile, required this.textbooks});

  final StudentProfile profile;
  final List<Textbook> textbooks;
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          color: Color(0xFF7A726A),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _TextbookRow extends StatelessWidget {
  const _TextbookRow({
    required this.name,
    required this.color,
    required this.progress,
    required this.current,
  });

  final String name;
  final Color color;
  final String progress;
  final bool current;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF0E6DA))),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 24,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            progress,
            style: TextStyle(
              fontSize: 12,
              color: current ? const Color(0xFF3F7DF6) : const Color(0xFFA89F95),
              fontWeight: current ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: Colors.white,
            activeTrackColor: const Color(0xFF3F7DF6),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _AuthRow extends StatelessWidget {
  const _AuthRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.trailing,
    required this.trailingColor,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String trailing;
  final Color trailingColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              trailing,
              style: TextStyle(
                color: trailingColor,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: Color(0xFFA89F95), size: 18),
          ],
        ),
      ),
    );
  }
}

class _SettingsBottomNav extends StatelessWidget {
  const _SettingsBottomNav({
    this.onHome,
    this.onCourse,
    this.onExam,
    this.onArchive,
  });

  final VoidCallback? onHome;
  final VoidCallback? onCourse;
  final VoidCallback? onExam;
  final VoidCallback? onArchive;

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
            const _NavItem(
              icon: Icons.person_outline,
              label: '我的',
              active: true,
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
