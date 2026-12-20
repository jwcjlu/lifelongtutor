import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/student_profile.dart';
import 'package:k12_student/models/textbook.dart';
import 'package:k12_student/screens/profile/settings_screen.dart';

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
    units: 8,
    knowledgePoints: 24,
  );
  const english = Textbook(
    id: 'pep-english-g3-a',
    name: '人教版英语三年级上册',
    subject: 'english',
    grade: 3,
    semester: '上',
    publisher: '人民教育出版社',
    units: 6,
    knowledgePoints: 18,
  );

  testWidgets('settings screen matches prototype profile textbooks and toggles',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: SettingsScreen(
          loadProfile: () async => const StudentProfile(
            userId: 'stu-1',
            nickname: '小明',
            grade: 3,
            activeTextbookId: 'pep-math-g3-a',
            enrolledTextbooks: [
              StudentTextbook(
                textbookId: 'pep-math-g3-a',
                masteryPathId: 'k12-pep-math-g3-a',
                overallMastery: 0.42,
              ),
              StudentTextbook(
                textbookId: 'pep-chinese-g3-a',
                masteryPathId: 'k12-pep-chinese-g3-a',
                overallMastery: 0.32,
              ),
              StudentTextbook(
                textbookId: 'pep-english-g3-a',
                masteryPathId: 'k12-pep-english-g3-a',
                overallMastery: 0.20,
              ),
            ],
          ),
          loadTextbooks: () async => const [math, chinese, english],
          teacherName: '李老师',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('我的'), findsWidgets);
    expect(find.text('小明'), findsOneWidget);
    expect(find.text('三年级 · 账号由家长管理'), findsOneWidget);
    expect(find.text('教材管理'), findsOneWidget);
    expect(find.text('人教版数学三年级上册'), findsOneWidget);
    expect(find.text('当前教材 · 42%'), findsOneWidget);
    expect(find.text('人教版语文三年级上册'), findsOneWidget);
    expect(find.text('32%'), findsOneWidget);
    expect(find.text('人教版英语三年级上册'), findsOneWidget);
    expect(find.text('20%'), findsOneWidget);
    expect(find.text('＋ 添加或切换教材'), findsOneWidget);
    expect(find.text('学习时长（家长设置）'), findsOneWidget);
    expect(find.text('每天最多学习'), findsOneWidget);
    expect(find.text('40 分钟'), findsOneWidget);
    expect(find.text('到时间会温柔提醒休息，保护眼睛'), findsOneWidget);
    expect(find.text('语音设置'), findsOneWidget);
    expect(find.text('老师语音朗读'), findsOneWidget);
    expect(find.text('按住说话'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('家长授权与隐私'), findsOneWidget);
    expect(find.text('已授权'), findsOneWidget);
    expect(find.text('我的 AI 老师'), findsOneWidget);
    expect(find.text('李老师'), findsOneWidget);
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('成就'), findsOneWidget);
  });
}
