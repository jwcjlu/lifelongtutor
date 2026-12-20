import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/textbook.dart';

void main() {
  test('parses textbook list payload from K12 API', () {
    final textbooks = Textbook.listFromJson({
      'textbooks': [
        {
          'id': 'pep-math-g3-a',
          'name': '人教版数学三年级上册',
          'subject': 'math',
          'grade': 3,
          'semester': '上',
          'publisher': '人民教育出版社',
          'units': 8,
          'knowledge_points': 29,
        }
      ],
    });

    expect(textbooks, hasLength(1));
    expect(textbooks.first.id, 'pep-math-g3-a');
    expect(textbooks.first.units, 8);
    expect(textbooks.first.knowledgePoints, 29);
  });
}
