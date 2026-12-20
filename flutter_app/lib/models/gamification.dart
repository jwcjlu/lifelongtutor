class GamificationState {
  const GamificationState({
    required this.studentId,
    this.points = 0,
    this.streakDays = 0,
    this.badges = const [],
  });

  final String studentId;
  final int points;
  final int streakDays;
  final List<String> badges;

  factory GamificationState.fromJson(Map<String, dynamic> json) {
    return GamificationState(
      studentId: json['student_id'] as String? ?? '',
      points: (json['points'] as num?)?.toInt() ?? 0,
      streakDays: (json['streak_days'] as num?)?.toInt() ?? 0,
      badges: (json['badges'] as List<dynamic>? ?? const [])
          .map((item) => '$item')
          .toList(),
    );
  }
}
