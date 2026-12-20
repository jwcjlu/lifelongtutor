import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/screens/errors/practice_plan_screen.dart';

void main() {
  testWidgets('practice plan matches prototype plans and tag manager',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: PracticePlanScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('错题管理'), findsOneWidget);
    expect(find.text('错题本'), findsOneWidget);
    expect(find.text('题库'), findsOneWidget);
    expect(find.text('练习计划'), findsOneWidget);
    expect(find.text('标签管理'), findsWidgets);
    expect(find.text('活跃练习计划'), findsOneWidget);
    expect(find.text('计划历史 ›'), findsOneWidget);
    expect(find.text('＋ 创建新计划'), findsOneWidget);
    expect(find.text('按知识点集中攻克'), findsOneWidget);
    expect(find.text('万以内进位加法 · 5 道错题'), findsOneWidget);
    expect(find.text('已完成 5/10 题 · 正确率 75%'), findsOneWidget);
    expect(find.text('按错误类型专项训练'), findsOneWidget);
    expect(find.text('计算错误防错速算 · 7 道错题'), findsOneWidget);
    expect(find.text('已完成 2/7 题 · 正确率 50%'), findsOneWidget);
    expect(find.text('考前综合复习'), findsOneWidget);
    expect(find.text('期中模拟卷 · 12 题'), findsOneWidget);
    expect(find.text('已完成 0/12 题 · 待开始'), findsOneWidget);
    expect(find.text('每日 3 题'), findsOneWidget);
    expect(find.text('今日待复习 3 道'), findsOneWidget);
    expect(find.text('连续答对 2 次升级已掌握'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('标签管理'), findsWidgets);
    expect(find.text('编辑'), findsOneWidget);
    expect(find.text('错误类型'), findsOneWidget);
    expect(find.text('计算错误 14'), findsOneWidget);
    expect(find.text('审题不清 9'), findsOneWidget);
    expect(find.text('概念混淆 6'), findsOneWidget);
    expect(find.text('公式用错 4'), findsOneWidget);
    expect(find.text('难度'), findsOneWidget);
    expect(find.text('简单 12'), findsOneWidget);
    expect(find.text('中等 17'), findsOneWidget);
    expect(find.text('较难 7'), findsOneWidget);
    expect(find.text('来源'), findsOneWidget);
    expect(find.text('课后作业 11'), findsOneWidget);
    expect(find.text('单元测试 8'), findsOneWidget);
    expect(find.text('期中考试 6'), findsOneWidget);
    expect(find.text('家长导入 5'), findsOneWidget);
    expect(find.text('状态'), findsOneWidget);
    expect(find.text('待复习 12'), findsOneWidget);
    expect(find.text('复习中 9'), findsOneWidget);
    expect(find.text('已巩固 8'), findsOneWidget);
    expect(find.text('已掌握 7'), findsOneWidget);
    expect(find.text('自定义'), findsOneWidget);
    expect(find.text('粗心大意 5'), findsOneWidget);
    expect(find.text('考前必看 3'), findsOneWidget);
    expect(find.text('＋ 新建'), findsOneWidget);
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('课程'), findsOneWidget);
  });

  testWidgets('creating a plan calls the practice plan API', (tester) async {
    var created = false;
    await tester.pumpWidget(
      MaterialApp(
        home: PracticePlanScreen(
          onCreatePlan: () async {
            created = true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('＋ 创建新计划'));
    await tester.pumpAndSettle();
    expect(created, isTrue);
  });
}
