class StudentTextbook {
  const StudentTextbook({
    required this.textbookId,
    required this.masteryPathId,
    this.startedAt = 0,
    this.lastStudiedAt = 0,
    this.overallMastery = 0,
    this.completedKps = 0,
    this.totalKps = 0,
  });

  final String textbookId;
  final String masteryPathId;
  final double startedAt;
  final double lastStudiedAt;
  final double overallMastery;
  final int completedKps;
  final int totalKps;

  factory StudentTextbook.fromJson(Map<String, dynamic> json) {
    return StudentTextbook(
      textbookId: json['textbook_id'] as String,
      masteryPathId: json['mastery_path_id'] as String,
      startedAt: (json['started_at'] as num?)?.toDouble() ?? 0,
      lastStudiedAt: (json['last_studied_at'] as num?)?.toDouble() ?? 0,
      overallMastery: (json['overall_mastery'] as num?)?.toDouble() ?? 0,
      completedKps: (json['completed_kps'] as num?)?.toInt() ?? 0,
      totalKps: (json['total_kps'] as num?)?.toInt() ?? 0,
    );
  }
}

class StudentProfile {
  const StudentProfile({
    required this.userId,
    required this.nickname,
    required this.grade,
    this.enrolledTextbooks = const [],
    this.activeTextbookId,
  });

  final String userId;
  final String nickname;
  final int grade;
  final List<StudentTextbook> enrolledTextbooks;
  final String? activeTextbookId;

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    final enrolled = json['enrolled_textbooks'] as List<dynamic>? ?? const [];
    return StudentProfile(
      userId: json['user_id'] as String,
      nickname: json['nickname'] as String? ?? '',
      grade: (json['grade'] as num?)?.toInt() ?? 0,
      enrolledTextbooks: enrolled
          .map(
            (item) => StudentTextbook.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      activeTextbookId: json['active_textbook_id'] as String?,
    );
  }
}
