import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/textbook.dart';
import 'package:k12_student/screens/course_browser/textbook_detail_screen.dart';

void main() {
  test('parses textbook detail with modules and knowledge points', () {
    final detail = TextbookDetail.fromJson({
      'id': 'pep-math-g3-a',
      'name': '人教版数学三年级上册',
      'subject': 'math',
      'grade': 3,
      'semester': '上',
      'publisher': '人民教育出版社',
      'units': 8,
      'knowledge_points': 29,
      'modules': [
        {
          'id': 'pep-m3-u1',
          'name': '时、分、秒',
          'order': 1,
          'source_pages': '第2-8页',
          'knowledge_points': [
            {'kp_id': 'pep-m3-u1-k1', 'name': '认识秒'},
            {'kp_id': 'pep-m3-u1-k2', 'name': '时间单位的换算'},
          ],
        }
      ],
    });

    expect(detail.textbook.id, 'pep-math-g3-a');
    expect(detail.modules, hasLength(1));
    expect(detail.modules.first.name, '时、分、秒');
    expect(detail.modules.first.knowledgePoints.first.name, '认识秒');
  });

  testWidgets('textbook detail matches prototype hero stats and catalog',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TextbookDetailScreen(
          textbookId: 'pep-math-g3-a',
          loadDetail: (_) async => TextbookDetail(
            textbook: const Textbook(
              id: 'pep-math-g3-a',
              name: '人教版数学三年级上册',
              subject: 'math',
              grade: 3,
              semester: '上',
              publisher: '人民教育出版社',
              units: 8,
              knowledgePoints: 29,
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
          enrollTextbook: (_) async => const EnrollResult(
            pathId: 'k12-pep-math-g3-a',
            textbookId: 'pep-math-g3-a',
            status: 'enrolled',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('教材详情'), findsOneWidget);
    expect(find.text('人教版数学三年级上册'), findsOneWidget);
    expect(find.text('人民教育出版社'), findsOneWidget);
    expect(find.text('推荐老师：李老师'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('个单元'), findsOneWidget);
    expect(find.text('29'), findsOneWidget);
    expect(find.text('个知识点'), findsOneWidget);
    expect(find.text('教材目录'), findsOneWidget);
    expect(find.textContaining('时、分、秒'), findsOneWidget);
    expect(find.text('开始学习这本教材'), findsOneWidget);
  });
}
