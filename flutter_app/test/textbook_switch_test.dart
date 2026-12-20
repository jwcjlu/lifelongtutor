import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

  testWidgets('tapping current textbook opens prototype switch sheet',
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
              StudentTextbook(
                textbookId: 'pep-chinese-g3-a',
                masteryPathId: 'k12-pep-chinese-g3-a',
                overallMastery: 0.32,
                completedKps: 9,
                totalKps: 28,
              ),
            ],
          ),
          loadTextbooks: () async => const [math, chinese],
          loadGamification: () async => const GamificationState(
            studentId: 'stu-1',
            streakDays: 7,
          ),
          loadPets: () async => const PetCollection(studentId: 'stu-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-current-book')));
    await tester.pumpAndSettle();

    expect(find.text('切换当前教材'), findsOneWidget);
    expect(find.text('每本教材都有自己的学习进度'), findsOneWidget);
    expect(find.text('人教版数学三年级上册'), findsWidgets);
    expect(find.text('人教版语文三年级上册'), findsOneWidget);
    expect(find.textContaining('已掌握 13 / 32'), findsOneWidget);
    expect(find.text('＋ 添加新教材'), findsOneWidget);
    expect(find.text('切换教材不会丢失进度，随时可以回来'), findsOneWidget);
  });

  testWidgets('picking another textbook updates the home book chip',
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
              StudentTextbook(
                textbookId: 'pep-chinese-g3-a',
                masteryPathId: 'k12-pep-chinese-g3-a',
                overallMastery: 0.32,
                completedKps: 9,
                totalKps: 28,
              ),
            ],
          ),
          loadTextbooks: () async => const [math, chinese],
          loadGamification: () async => const GamificationState(
            studentId: 'stu-1',
            streakDays: 7,
          ),
          loadPets: () async => const PetCollection(studentId: 'stu-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-current-book')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('人教版语文三年级上册'));
    await tester.pumpAndSettle();

    expect(find.text('切换当前教材'), findsNothing);
    expect(find.byKey(const Key('home-current-book')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('home-current-book')),
        matching: find.text('人教版语文三年级上册'),
      ),
      findsOneWidget,
    );
  });
}
