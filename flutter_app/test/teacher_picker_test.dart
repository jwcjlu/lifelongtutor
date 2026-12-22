import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/teacher_persona.dart';
import 'package:k12_student/models/teaching_skill.dart';
import 'package:k12_student/screens/teacher_creator/teacher_picker_screen.dart';

void main() {
  test('parses teacher preset payload', () {
    final presets = TeacherPersona.listFromJson({
      'presets': [
        {
          'id': 'teacher_li',
          'name': '李老师',
          'description': '温和耐心',
          'subjects': ['math'],
          'grade_range': [1, 6],
          'tone': 'warm',
          'voice_id': 'zh-CN-XiaoxiaoNeural',
          'avatar_preset': 'li',
        }
      ],
    });
    expect(presets.single.id, 'teacher_li');
    expect(presets.single.name, '李老师');
  });

  testWidgets('student can pick a teacher preset', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    TeacherPersona? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: TeacherPickerScreen(
          loadPresets: () async => const [
            TeacherPersona(
              id: 'teacher_li',
              name: '李老师',
              description: '温和耐心',
            ),
          ],
          onPicked: (persona) => picked = persona,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('我的 AI 老师'), findsOneWidget);
    await tester.tap(find.text('李老师'));
    await tester.pump();
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存并使用这位老师'));
    await tester.pump();
    expect(picked?.id, 'teacher_li');
  });

  testWidgets('teacher creator matches prototype styles preview and save',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: TeacherPickerScreen(
          loadPresets: () async => const [
            TeacherPersona(id: 'teacher_li', name: '李老师', description: '鼓励型'),
            TeacherPersona(id: 'teacher_wang', name: '王老师', description: '温和型'),
            TeacherPersona(id: 'teacher_robot', name: '机器人伙伴', description: '活力型'),
            TeacherPersona(id: 'teacher_captain', name: '科学队长', description: '幽默型'),
          ],
          loadTeachingSkills: () async => const [
            TeachingSkill(id: 'k12-socratic', name: 'k12-socratic'),
            TeachingSkill(id: 'k12-step-by-step', name: 'k12-step-by-step'),
          ],
          onPicked: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('我的 AI 老师'), findsOneWidget);
    expect(find.text('选择一位老师'), findsOneWidget);
    expect(find.text('李老师'), findsWidgets);
    expect(find.text('王老师'), findsOneWidget);
    expect(find.text('机器人伙伴'), findsOneWidget);
    expect(find.text('科学队长'), findsOneWidget);
    expect(find.text('说话风格'), findsOneWidget);
    expect(find.text('鼓励型'), findsWidgets);
    expect(find.text('幽默型'), findsWidgets);
    expect(find.text('讲解方式'), findsOneWidget);
    expect(find.text('k12-socratic'), findsOneWidget);
    expect(find.text('k12-step-by-step'), findsOneWidget);
    expect(find.text('衣服颜色'), findsOneWidget);
    expect(find.text('甜美女声'), findsOneWidget);
    expect(find.textContaining('语速'), findsOneWidget);
    expect(find.text('0.9 ×'), findsOneWidget);
    expect(find.text('预览 · 示例对话'), findsOneWidget);
    expect(find.text('保存并使用这位老师'), findsOneWidget);
    expect(find.text('也可以创建一位全新的老师'), findsOneWidget);
  });
}
