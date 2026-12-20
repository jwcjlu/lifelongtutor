import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/student_profile.dart';

void main() {
  test('parses student profile payload from K12 API', () {
    final profile = StudentProfile.fromJson({
      'user_id': 'stu-1',
      'nickname': '小明',
      'grade': 3,
      'active_textbook_id': 'pep-math-g3-a',
      'enrolled_textbooks': [
        {
          'textbook_id': 'pep-math-g3-a',
          'mastery_path_id': 'k12-pep-math-g3-a',
          'started_at': 1.0,
          'last_studied_at': 2.0,
          'overall_mastery': 0.4,
          'completed_kps': 4,
          'total_kps': 29,
        }
      ],
    });

    expect(profile.userId, 'stu-1');
    expect(profile.nickname, '小明');
    expect(profile.grade, 3);
    expect(profile.activeTextbookId, 'pep-math-g3-a');
    expect(profile.enrolledTextbooks, hasLength(1));
    expect(profile.enrolledTextbooks.first.masteryPathId, 'k12-pep-math-g3-a');
  });
}
