import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/main.dart';
import 'package:k12_student/models/student_profile.dart';
import 'package:k12_student/models/textbook.dart';
import 'package:k12_student/screens/textbook_selector/textbook_selector_screen.dart';

void main() {
  const math = Textbook(
    id: 'pep-math-g3-a',
    name: '人教版数学三年级上册',
    subject: 'math',
    grade: 3,
    semester: '上',
    publisher: '人民教育出版社',
    units: 8,
    knowledgePoints: 29,
  );
  const chinese = Textbook(
    id: 'pep-chinese-g3-a',
    name: '人教版语文三年级上册',
    subject: 'chinese',
    grade: 3,
    semester: '上',
    publisher: '人民教育出版社',
    units: 4,
    knowledgePoints: 8,
  );

  testWidgets('textbook selector matches prototype filters and cards',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TextbookSelectorScreen(
          loadTextbooks: () async => const [math, chinese],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('选择教材'), findsOneWidget);
    expect(find.text('搜索教材名称、版本（如人教版、北师大版）…'), findsOneWidget);
    expect(find.text('年级'), findsOneWidget);
    expect(find.text('三年级'), findsOneWidget);
    expect(find.text('数学'), findsWidgets);
    expect(find.text('语文'), findsOneWidget);
    expect(find.text('人教版数学三年级上册'), findsOneWidget);
    expect(find.textContaining('8 个单元'), findsOneWidget);
    expect(find.text('查看详情'), findsWidgets);
  });

  testWidgets('textbook selector filters by subject and search', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TextbookSelectorScreen(
          loadTextbooks: () async => const [math, chinese],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('语文'));
    await tester.pumpAndSettle();
    expect(find.text('人教版语文三年级上册'), findsOneWidget);
    expect(find.text('人教版数学三年级上册'), findsNothing);

    await tester.enterText(find.byKey(const Key('book-search')), '北师大');
    await tester.pumpAndSettle();
    expect(find.text('没有找到匹配的教材，换个关键词试试吧'), findsOneWidget);
  });

  testWidgets('after parent consent the app opens textbook selector',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      K12StudentApp(
        loadProfile: () async => const StudentProfile(
          userId: 'stu-1',
          nickname: '小明',
          grade: 3,
        ),
        loadTextbooks: () async => const [math, chinese],
      ),
    );

    await tester.enterText(find.byKey(const Key('login-account')), '13800138000');
    await tester.enterText(find.byKey(const Key('login-code')), '123456');
    await tester.ensureVisible(find.byKey(const Key('login-agree')));
    await tester.tap(find.byKey(const Key('login-agree')));
    await tester.pump();
    await tester.ensureVisible(find.text('登录 / 注册'));
    await tester.tap(find.text('登录 / 注册'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('consent-code')), '123456');
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(Key('consent-item-$i')));
      await tester.pump();
    }
    await tester.tap(find.text('家长同意并继续'));
    await tester.pumpAndSettle();

    expect(find.text('选择教材'), findsOneWidget);
    expect(find.text('人教版数学三年级上册'), findsOneWidget);
  });
}
