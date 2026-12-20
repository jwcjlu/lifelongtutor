import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/main.dart';
import 'package:k12_student/models/gamification.dart';
import 'package:k12_student/models/student_profile.dart';
import 'package:k12_student/models/textbook.dart';

void main() {
  test('parses gamification payload', () {
    final state = GamificationState.fromJson({
      'student_id': 'stu-1',
      'points': 10,
      'streak_days': 3,
      'badges': ['first_mastery'],
    });
    expect(state.points, 10);
    expect(state.streakDays, 3);
  });

  testWidgets('home shows points and can check in', (tester) async {
    var checkedIn = false;
    await tester.pumpWidget(
      K12StudentApp(
        skipLogin: true,
        loadProfile: () async => const StudentProfile(
          userId: 'stu-1',
          nickname: '小明',
          grade: 3,
        ),
        loadTextbooks: () async => const <Textbook>[],
        loadGamification: () async => const GamificationState(
          studentId: 'stu-1',
          points: 10,
          streakDays: 2,
        ),
        checkIn: () async {
          checkedIn = true;
          return const GamificationState(
            studentId: 'stu-1',
            points: 10,
            streakDays: 3,
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('积分 10'), findsOneWidget);
    expect(find.textContaining('连续打卡 2 天'), findsOneWidget);
    await tester.tap(find.text('今日打卡'));
    await tester.pumpAndSettle();
    expect(checkedIn, isTrue);
    expect(find.textContaining('连续打卡 3 天'), findsOneWidget);
  });
}
