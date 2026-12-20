import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/student_profile.dart';
import 'package:k12_student/models/textbook.dart';
import 'package:k12_student/screens/course_browser/course_tree_screen.dart';

Future<void> _phoneSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  const math = Textbook(
    id: 'pep-math-g3-a',
    name: '人教版数学三年级上册',
    subject: 'math',
    grade: 3,
    semester: '上',
    publisher: '人民教育出版社',
    units: 3,
    knowledgePoints: 6,
  );

  testWidgets('course tree matches prototype hero legend and knowledge states',
      (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: CourseTreeScreen(
          textbookId: 'pep-math-g3-a',
          loadDetail: (_) async => TextbookDetail(
            textbook: math,
            modules: const [
              TextbookModule(
                id: 'pep-m3-u1',
                name: '时、分、秒',
                order: 1,
                knowledgePoints: [
                  KnowledgePointSummary(id: 'k1', name: '认识秒'),
                  KnowledgePointSummary(id: 'k2', name: '时间单位的换算'),
                  KnowledgePointSummary(id: 'k3', name: '经过时间的计算'),
                ],
              ),
              TextbookModule(
                id: 'pep-m3-u2',
                name: '万以内的加法和减法（一）',
                order: 2,
                knowledgePoints: [
                  KnowledgePointSummary(id: 'k4', name: '万以内的进位加法'),
                  KnowledgePointSummary(id: 'k5', name: '万以内的退位减法'),
                  KnowledgePointSummary(id: 'k6', name: '加减法的验算'),
                ],
              ),
            ],
          ),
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
                completedKps: 3,
                totalKps: 6,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('课程'), findsWidgets);
    expect(find.text('人教版数学三年级上册'), findsWidgets);
    expect(find.text('已掌握 3 / 6 个知识点'), findsOneWidget);
    expect(find.text('42%'), findsOneWidget);
    expect(find.text('已掌握'), findsWidgets);
    expect(find.text('学习中'), findsWidgets);
    expect(find.text('未开始'), findsWidgets);
    expect(find.text('未解锁'), findsWidgets);
    expect(find.textContaining('第一单元'), findsOneWidget);
    expect(find.text('认识秒'), findsOneWidget);
    expect(find.text('万以内的进位加法'), findsOneWidget);
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('拍试卷'), findsOneWidget);
  });
}
