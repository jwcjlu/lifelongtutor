import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/main.dart';
import 'package:k12_student/models/student_profile.dart';
import 'package:k12_student/models/textbook.dart';

void main() {
  testWidgets('home screen greets the student and lists textbooks', (tester) async {
    await tester.pumpWidget(
      K12StudentApp(
        skipLogin: true,
        loadProfile: () async => const StudentProfile(
          userId: 'stu-1',
          nickname: '小明',
          grade: 3,
        ),
        loadTextbooks: () async => [
          const Textbook(
            id: 'pep-math-g3-a',
            name: '人教版数学三年级上册',
            subject: 'math',
            grade: 3,
            semester: '上',
            publisher: '人民教育出版社',
            units: 8,
            knowledgePoints: 29,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('你好，小明！'), findsOneWidget);
    expect(find.text('选择教材'), findsOneWidget);
    expect(find.text('人教版数学三年级上册'), findsOneWidget);
    expect(find.textContaining('8 个单元'), findsOneWidget);
  });
}
