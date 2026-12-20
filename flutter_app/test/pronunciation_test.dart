import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/screens/language/pronunciation_screen.dart';

void main() {
  testWidgets('pronunciation screen matches prototype scoring and cloze',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: PronunciationScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('发音评测与语境运用'), findsOneWidget);
    expect(find.text('英语发音评测'), findsOneWidget);
    expect(find.text('英语专属'), findsOneWidget);
    expect(find.text('标准发音'), findsOneWidget);
    expect(find.text('example'), findsOneWidget);
    expect(find.text('慢速播放'), findsOneWidget);
    expect(find.text('0.75x'), findsOneWidget);
    expect(find.text('按住录音'), findsOneWidget);
    expect(find.text('标准'), findsOneWidget);
    expect(find.text('/ɪɡˈzæm.pəl/'), findsOneWidget);
    expect(find.text('标准 æ'), findsOneWidget);
    expect(find.text('你说'), findsOneWidget);
    expect(find.textContaining('ɑː'), findsWidgets);
    expect(find.text('你说 ɑː'), findsOneWidget);
    expect(find.text('相似度'), findsOneWidget);
    expect(find.text('85%'), findsOneWidget);
    expect(find.text('提示：注意 æ vs ɑː'), findsOneWidget);
    expect(find.text('再试一次'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('语文语境运用'), findsOneWidget);
    expect(find.text('语文专属'), findsOneWidget);
    expect(find.text('选择合适的词语填空：'), findsOneWidget);
    expect(find.textContaining('小明'), findsOneWidget);
    expect(find.textContaining('地完成了作业'), findsOneWidget);
    expect(find.text('认真'), findsWidgets);
    expect(find.text('认识'), findsOneWidget);
    expect(find.text('真实'), findsOneWidget);
    expect(find.text('自己造句'), findsOneWidget);
    expect(find.text('提交答案'), findsOneWidget);
  });
}
