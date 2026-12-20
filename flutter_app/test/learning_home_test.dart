import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/main.dart';
import 'package:k12_student/models/gamification.dart';
import 'package:k12_student/models/pet.dart';
import 'package:k12_student/models/student_profile.dart';
import 'package:k12_student/models/textbook.dart';
import 'package:k12_student/screens/home/learning_home_screen.dart';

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
    units: 8,
    knowledgePoints: 29,
  );

  testWidgets('learning home matches prototype greeting pets todos and nav',
      (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: LearningHomeScreen(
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
                completedKps: 13,
                totalKps: 32,
              ),
            ],
          ),
          loadTextbooks: () async => const [math],
          loadGamification: () async => const GamificationState(
            studentId: 'stu-1',
            points: 10,
            streakDays: 7,
          ),
          loadPets: () async => const PetCollection(
            studentId: 'stu-1',
            petFood: 3,
            pets: {
              'math': Pet(
                id: 'pet-math',
                subject: 'math',
                species: 'dragon',
                name: '小火',
                level: 12,
                happiness: 62,
              ),
              'chinese': Pet(
                id: 'pet-chinese',
                subject: 'chinese',
                species: 'cat',
                name: '喵喵',
                level: 8,
                happiness: 50,
              ),
              'english': Pet(
                id: 'pet-english',
                subject: 'english',
                species: 'parrot',
                name: '喳喳',
                level: 5,
                happiness: 34,
              ),
            },
          ),
          teacherName: '李老师',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('下午好，小明！'), findsOneWidget);
    expect(find.textContaining('人教版'), findsWidgets);
    expect(find.text('连续 7 天'), findsOneWidget);
    expect(find.text('李老师'), findsOneWidget);
    expect(find.text('继续学习'), findsOneWidget);
    expect(find.text('我的学习伙伴'), findsOneWidget);
    expect(find.text('食物 × 3'), findsOneWidget);
    expect(find.textContaining('小火'), findsOneWidget);
    expect(find.text('待完成'), findsOneWidget);
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('课程'), findsOneWidget);
    expect(find.text('拍试卷'), findsOneWidget);
    expect(find.text('成就'), findsOneWidget);
    expect(find.text('我的'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('我的学科'), findsOneWidget);
    expect(find.text('数学'), findsOneWidget);
    expect(find.text('语文'), findsOneWidget);
    expect(find.text('英语'), findsOneWidget);
    expect(find.text('科学'), findsOneWidget);
    expect(find.textContaining('错题管理'), findsOneWidget);
    expect(find.textContaining('语言学习'), findsOneWidget);
  });

  testWidgets('after enrolling a textbook the app opens learning home',
      (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(
      K12StudentApp(
        loadProfile: () async => const StudentProfile(
          userId: 'stu-1',
          nickname: '小明',
          grade: 3,
        ),
        loadTextbooks: () async => const [math],
        loadTextbookDetail: (_) async => TextbookDetail(
          textbook: math,
          modules: const [
            TextbookModule(
              id: 'pep-m3-u1',
              name: '时、分、秒',
              order: 1,
              knowledgePoints: [
                KnowledgePointSummary(id: 'pep-m3-u1-k1', name: '认识秒'),
              ],
            ),
          ],
        ),
        enrollTextbook: (_) async => const EnrollResult(
          pathId: 'k12-pep-math-g3-a',
          textbookId: 'pep-math-g3-a',
          status: 'enrolled',
        ),
        loadGamification: () async => const GamificationState(
          studentId: 'stu-1',
          points: 10,
          streakDays: 7,
        ),
        loadPets: () async => const PetCollection(
          studentId: 'stu-1',
          petFood: 3,
        ),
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

    await tester.tap(find.text('人教版数学三年级上册'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('开始学习这本教材'));
    await tester.pumpAndSettle();

    expect(find.text('下午好，小明！'), findsOneWidget);
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('拍试卷'), findsOneWidget);
  });
}
