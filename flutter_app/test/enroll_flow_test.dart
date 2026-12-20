import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/main.dart';
import 'package:k12_student/models/student_profile.dart';
import 'package:k12_student/models/textbook.dart';

void main() {
  testWidgets('student opens a textbook and enrolls to start learning', (tester) async {
    var enrolledId = '';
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
        loadTextbookDetail: (id) async => TextbookDetail(
          textbook: const Textbook(
            id: 'pep-math-g3-a',
            name: '人教版数学三年级上册',
            subject: 'math',
            grade: 3,
            semester: '上',
            publisher: '人民教育出版社',
            units: 1,
            knowledgePoints: 2,
          ),
          modules: const [
            TextbookModule(
              id: 'pep-m3-u1',
              name: '时、分、秒',
              order: 1,
              sourcePages: '第2-8页',
              knowledgePoints: [
                KnowledgePointSummary(id: 'pep-m3-u1-k1', name: '认识秒'),
              ],
            ),
          ],
        ),
        enrollTextbook: (id) async {
          enrolledId = id;
          return const EnrollResult(
            pathId: 'k12-pep-math-g3-a',
            textbookId: 'pep-math-g3-a',
            status: 'enrolled',
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('人教版数学三年级上册'));
    await tester.pumpAndSettle();

    expect(find.textContaining('时、分、秒'), findsOneWidget);
    expect(find.text('认识秒'), findsOneWidget);

    await tester.tap(find.text('开始学习这本教材'));
    await tester.pumpAndSettle();

    expect(enrolledId, 'pep-math-g3-a');
    expect(find.text('已加入学习'), findsOneWidget);
  });
}
