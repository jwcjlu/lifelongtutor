class ExamWeakPoint {
  const ExamWeakPoint({
    required this.kpId,
    required this.name,
    required this.level,
    required this.accuracy,
  });

  final String kpId;
  final String name;
  final String level;
  final double accuracy;
}

class ExamAction {
  const ExamAction({
    required this.kpId,
    required this.kpName,
    required this.actionType,
    required this.description,
  });

  final String kpId;
  final String kpName;
  final String actionType;
  final String description;
}

class ExamDiagnosisResult {
  const ExamDiagnosisResult({
    required this.examTitle,
    required this.studentScore,
    required this.totalScore,
    required this.criticalKpCount,
    required this.weakPoints,
    required this.actions,
  });

  final String examTitle;
  final int studentScore;
  final int totalScore;
  final int criticalKpCount;
  final List<ExamWeakPoint> weakPoints;
  final List<ExamAction> actions;

  factory ExamDiagnosisResult.fromJson(Map<String, dynamic> json) {
    final report = Map<String, dynamic>.from(json['report'] as Map? ?? const {});
    final plan = Map<String, dynamic>.from(json['plan'] as Map? ?? const {});
    final breakdown = report['kp_breakdown'] as List<dynamic>? ?? const [];
    final actions = plan['immediate_actions'] as List<dynamic>? ?? const [];
    return ExamDiagnosisResult(
      examTitle: report['exam_title'] as String? ?? '',
      studentScore: (report['student_score'] as num?)?.toInt() ?? 0,
      totalScore: (report['total_score'] as num?)?.toInt() ?? 0,
      criticalKpCount: (report['critical_kp_count'] as num?)?.toInt() ?? 0,
      weakPoints: breakdown.map((item) {
        final row = Map<String, dynamic>.from(item as Map);
        return ExamWeakPoint(
          kpId: row['kp_id'] as String? ?? '',
          name: row['kp_name'] as String? ?? '',
          level: row['weakness_level'] as String? ?? '',
          accuracy: (row['accuracy'] as num?)?.toDouble() ?? 0,
        );
      }).toList(),
      actions: actions.map((item) {
        final row = Map<String, dynamic>.from(item as Map);
        return ExamAction(
          kpId: row['kp_id'] as String? ?? '',
          kpName: row['kp_name'] as String? ?? '',
          actionType: row['action_type'] as String? ?? '',
          description: row['description'] as String? ?? '',
        );
      }).toList(),
    );
  }
}
