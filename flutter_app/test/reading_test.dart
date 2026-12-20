import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/screens/language/reading_screen.dart';

void main() {
  testWidgets('reading screen matches prototype recitation and poem check',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: ReadingScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('语文专项训练'), findsOneWidget);
    expect(find.text('课文朗读评测'), findsOneWidget);
    expect(find.text('三上 · 第一课'), findsOneWidget);
    expect(find.text('课本原文'), findsOneWidget);
    expect(find.textContaining('春天来了，小草从地里'), findsWidgets);
    expect(find.text('TTS 范读'), findsOneWidget);
    expect(find.text('跟读录音'), findsOneWidget);
    expect(find.text('你的朗读'), findsOneWidget);
    expect(find.text('✗ 钻 → 长（读错字）'), findsOneWidget);
    expect(find.text('朗读成绩单'), findsOneWidget);
    expect(find.textContaining('准确率'), findsOneWidget);
    expect(find.text('95%'), findsOneWidget);
    expect(find.textContaining('流畅度'), findsOneWidget);
    expect(find.text('正常'), findsOneWidget);
    expect(find.text('较上次 +3%'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('古诗文背诵检查'), findsOneWidget);
    expect(find.text('按教材课次'), findsOneWidget);
    expect(find.text('《山行》'), findsOneWidget);
    expect(find.text('三年级上 · 第 4 课'), findsOneWidget);
    expect(find.text('已背熟'), findsOneWidget);
    expect(find.text('《赠刘景文》'), findsWidgets);
    expect(find.text('三年级上 · 第 8 课'), findsOneWidget);
    expect(find.text('待复习'), findsOneWidget);
    expect(find.text('背诵检测 · 《赠刘景文》'), findsOneWidget);
    expect(find.text('上句'), findsOneWidget);
    expect(find.text('荷尽已无擎雨盖，'), findsOneWidget);
    expect(find.text('请背出'), findsOneWidget);
    expect(find.text('菊残犹有傲霜枝。'), findsOneWidget);
    expect(find.text('按住语音背下句'), findsOneWidget);
    expect(find.text('自动比对原文 · 背错加入待复习'), findsOneWidget);
    expect(find.text('比对结果：正确 ✓'), findsOneWidget);
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('课程'), findsOneWidget);
  });
}
