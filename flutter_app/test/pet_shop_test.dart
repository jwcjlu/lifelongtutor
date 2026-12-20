import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/screens/pets/pet_shop_screen.dart';

void main() {
  testWidgets('pet shop matches prototype preview tabs and skins',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: PetShopScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('宠物商店'), findsOneWidget);
    expect(find.text('380'), findsOneWidget);
    expect(find.text('小火 · 数学龙'), findsOneWidget);
    expect(find.text('当前装扮：星空小龙'), findsOneWidget);
    expect(find.text('👆 点击商品可预览试穿'), findsOneWidget);
    expect(find.text('皮肤'), findsOneWidget);
    expect(find.text('配饰'), findsOneWidget);
    expect(find.text('玩具'), findsOneWidget);
    expect(find.text('特效'), findsOneWidget);
    expect(find.text('星空小龙'), findsOneWidget);
    expect(find.text('彩虹鳞片'), findsOneWidget);
    expect(find.text('机甲火龙'), findsOneWidget);
    expect(find.text('海洋泡泡'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    expect(find.text('装备中'), findsOneWidget);
    expect(find.text('已拥有 · 装备'), findsOneWidget);
    expect(find.text('立即兑换'), findsWidgets);
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('课程'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -240));
    await tester.pumpAndSettle();
    expect(find.text('星星通过完成学习任务获得，兑换后可随时更换装扮'), findsOneWidget);

    await tester.tap(find.text('配饰'));
    await tester.pumpAndSettle();
    expect(find.text('博士帽'), findsOneWidget);
    expect(find.text('星光围巾'), findsOneWidget);
    expect(find.text('小皇冠'), findsOneWidget);
    expect(find.text('魔法眼镜'), findsOneWidget);
  });
}
