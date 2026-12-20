import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/learning_archive.dart';
import 'package:k12_student/screens/profile/archive_screen.dart';

void main() {
  test('parses archive summary and heatmap', () {
    final archive = LearningArchive.fromJson({
      'summary': {
        'math.grade3.measurement.time_conversion': {
          'canonical_id': 'math.grade3.measurement.time_conversion',
          'canonical_name': '时间单位换算',
          'overall_mastery': 0.4,
        },
      },
      'heatmap': {
        'math.grade3.measurement.time_conversion': 'critical',
      },
    });
    expect(archive.items.single.name, '时间单位换算');
    expect(archive.items.single.level, 'critical');
  });

  testWidgets('archive screen shows weak knowledge points', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: ArchiveScreen(
          loadArchive: () async => LearningArchive.fromJson({
            'summary': {
              'math.grade3.measurement.time_conversion': {
                'canonical_id': 'math.grade3.measurement.time_conversion',
                'canonical_name': '时间单位换算',
                'overall_mastery': 0.4,
              },
            },
            'heatmap': {
              'math.grade3.measurement.time_conversion': 'critical',
            },
          }),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('学习档案'), findsWidgets);
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('时间单位换算'), findsOneWidget);
    expect(find.textContaining('critical'), findsOneWidget);
  });

  testWidgets('archive screen matches prototype stats badges calendar and timeline',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: ArchiveScreen(
          loadArchive: () async => LearningArchive.fromJson({
            'summary': {
              'math.grade3.measurement.time_conversion': {
                'canonical_id': 'math.grade3.measurement.time_conversion',
                'canonical_name': '时间单位换算',
                'overall_mastery': 0.4,
              },
            },
            'heatmap': {
              'math.grade3.measurement.time_conversion': 'critical',
            },
          }),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('成就与学习档案'), findsOneWidget);
    expect(find.text('小明'), findsOneWidget);
    expect(find.text('学过的教材'), findsOneWidget);
    expect(find.text('已掌握知识点'), findsOneWidget);
    expect(find.text('总学习时长'), findsOneWidget);
    expect(find.text('徽章墙'), findsOneWidget);
    expect(find.text('已获得 6 / 10'), findsOneWidget);
    expect(find.text('初次上课'), findsOneWidget);
    expect(find.text('连续 7 天'), findsOneWidget);
    expect(find.text('口算小能手'), findsOneWidget);
    expect(find.text('试卷侦探'), findsOneWidget);
    expect(find.text('12 月打卡'), findsOneWidget);
    expect(find.text('本月学习 15 天'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('学习历程'), findsOneWidget);
    expect(find.textContaining('期中试卷诊断'), findsOneWidget);
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('成就'), findsOneWidget);
  });
}
