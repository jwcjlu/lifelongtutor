import 'package:flutter/material.dart';

import '../../models/teacher_persona.dart';
import '../../models/teaching_skill.dart';

typedef TeacherPresetLoader = Future<List<TeacherPersona>> Function();
typedef TeachingSkillLoader = Future<List<TeachingSkill>> Function();

class TeacherPickerScreen extends StatefulWidget {
  const TeacherPickerScreen({
    super.key,
    required this.loadPresets,
    required this.onPicked,
    this.loadTeachingSkills,
    this.onSkillPicked,
  });

  final TeacherPresetLoader loadPresets;
  final ValueChanged<TeacherPersona> onPicked;

  /// DeepTutor skills tagged `teaching` — the 教学方式 choices.
  final TeachingSkillLoader? loadTeachingSkills;
  final ValueChanged<TeachingSkill?>? onSkillPicked;

  @override
  State<TeacherPickerScreen> createState() => _TeacherPickerScreenState();
}

class _TeacherPickerScreenState extends State<TeacherPickerScreen> {
  static const _styles = ['鼓励型', '幽默型', '温和型', '活力型'];
  static const _colors = [
    Color(0xFF5B8DEF),
    Color(0xFFFF7A66),
    Color(0xFF2FB98A),
    Color(0xFFFFB23F),
    Color(0xFF8B6CF0),
  ];

  late Future<List<TeacherPersona>> _future;
  List<TeachingSkill> _skills = const [];
  TeachingSkill? _selectedSkill;
  TeacherPersona? _selected;
  String _style = '鼓励型';
  int _colorIndex = 0;
  double _speed = 0.9;

  @override
  void initState() {
    super.initState();
    _future = widget.loadPresets();
    _loadSkills();
  }

  Future<void> _loadSkills() async {
    final loader = widget.loadTeachingSkills;
    if (loader == null) {
      return;
    }
    try {
      final loaded = await loader();
      if (!mounted) {
        return;
      }
      setState(() {
        _skills = loaded;
        if (_selectedSkill == null && loaded.isNotEmpty) {
          _selectedSkill = loaded.first;
        }
      });
    } catch (_) {
      // Teaching methods are optional; the picker still works without them.
    }
  }

  List<TeacherPersona> _teachers(List<TeacherPersona> loaded) {
    // The list is DeepTutor's own personas (admin presets + user-authored);
    // show them all — no hardcoded K12 teachers.
    return loaded;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        child: FutureBuilder<List<TeacherPersona>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const Center(child: Text('老师列表加载失败。'));
            }
            final teachers = _teachers(snapshot.data ?? const <TeacherPersona>[]);
            final selected = _selected ?? (teachers.isEmpty ? null : teachers.first);
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        style: IconButton.styleFrom(backgroundColor: Colors.white),
                        icon: const Icon(Icons.arrow_back, color: Color(0xFF2E2A26)),
                      ),
                      const Expanded(
                        child: Text(
                          '我的 AI 老师',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    children: [
                      const Text(
                        '选择一位老师',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          for (var i = 0; i < teachers.length; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(
                              child: _TeacherCard(
                                persona: teachers[i],
                                selected: selected?.id == teachers[i].id,
                                onTap: () => setState(() => _selected = teachers[i]),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '自定义${selected?.name ?? '老师'}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '说话风格',
                        style: TextStyle(color: Color(0xFF7A726A), fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final style in _styles)
                            ChoiceChip(
                              label: Text(style),
                              selected: _style == style,
                              selectedColor: const Color(0xFFFF7A66),
                              labelStyle: TextStyle(
                                color: _style == style
                                    ? Colors.white
                                    : const Color(0xFF2E2A26),
                              ),
                              onSelected: (_) => setState(() => _style = style),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '讲解方式',
                        style: TextStyle(color: Color(0xFF7A726A), fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final skill in _skills)
                            ChoiceChip(
                              label: Text(skill.name),
                              selected: _selectedSkill?.id == skill.id,
                              selectedColor: const Color(0xFF3F7DF6),
                              labelStyle: TextStyle(
                                color: _selectedSkill?.id == skill.id
                                    ? Colors.white
                                    : const Color(0xFF2E2A26),
                              ),
                              onSelected: (_) {
                                setState(() => _selectedSkill = skill);
                                widget.onSkillPicked?.call(skill);
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Row(
                        children: [
                          Expanded(
                            child: Text(
                              '衣服颜色',
                              style: TextStyle(
                                color: Color(0xFF7A726A),
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Text(
                            '声音',
                            style: TextStyle(
                              color: Color(0xFF7A726A),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (var i = 0; i < _colors.length; i++) ...[
                            if (i > 0) const SizedBox(width: 12),
                            GestureDetector(
                              onTap: () => setState(() => _colorIndex = i),
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: _colors[i],
                                  shape: BoxShape.circle,
                                  border: _colorIndex == i
                                      ? Border.all(
                                          color: const Color(0xFF2E2A26),
                                          width: 2,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          ],
                          const Spacer(),
                          Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFF0E6DA)),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.volume_up,
                                  color: Color(0xFF3F7DF6),
                                  size: 18,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  '甜美女声',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                Icon(
                                  Icons.keyboard_arrow_down,
                                  color: Color(0xFF7A726A),
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              '语速（对小朋友稍慢一些）',
                              style: TextStyle(
                                color: Color(0xFF7A726A),
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Text(
                            '${_speed.toStringAsFixed(1)} ×',
                            style: const TextStyle(
                              color: Color(0xFF3F7DF6),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _speed,
                        min: 0.6,
                        max: 1.4,
                        onChanged: (value) => setState(() => _speed = value),
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBF7F2),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFF0E6DA)),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '预览 · 示例对话',
                              style: TextStyle(
                                color: Color(0xFFA89F95),
                                fontSize: 12,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text('小明，我们一起用小棒摆一摆，看看进位！'),
                            SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text('太棒了！你发现了进位的秘密，继续加油！'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          onPressed: selected == null
                              ? null
                              : () {
                                  widget.onSkillPicked?.call(_selectedSkill);
                                  widget.onPicked(selected);
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF3F7DF6),
                          ),
                          child: const Text('保存并使用这位老师'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '也可以创建一位全新的老师',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Color(0xFF3F7DF6), fontSize: 13),
                      ),
                    ],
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

class _TeacherCard extends StatelessWidget {
  const _TeacherCard({
    required this.persona,
    required this.selected,
    required this.onTap,
  });

  final TeacherPersona persona;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? const Color(0xFF3F7DF6) : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: Color(0xFFEAF2FF),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                persona.name.isEmpty ? '师' : persona.name.substring(0, 1),
                style: const TextStyle(fontSize: 20),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              persona.name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            Text(
              persona.description.isEmpty ? '老师' : persona.description,
              style: const TextStyle(fontSize: 11, color: Color(0xFFA89F95)),
            ),
          ],
        ),
      ),
    );
  }
}
