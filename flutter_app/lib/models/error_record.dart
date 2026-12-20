class ErrorRecord {
  const ErrorRecord({
    required this.questionId,
    required this.questionPreview,
    required this.subject,
    required this.kpId,
    this.studentId = '',
    this.status = 'pending',
    this.resolved = 0,
    this.reviewCorrectCount = 0,
  });

  final String studentId;
  final String questionId;
  final String questionPreview;
  final String subject;
  final String kpId;
  final String status;
  final int resolved;
  final int reviewCorrectCount;

  String get statusLabel {
    switch (status) {
      case 'reviewing':
        return '复习中';
      case 'consolidated':
        return '已巩固';
      case 'mastered':
        return '已掌握';
      default:
        return '待复习';
    }
  }

  factory ErrorRecord.fromJson(Map<String, dynamic> json) {
    return ErrorRecord(
      studentId: json['student_id'] as String? ?? '',
      questionId: json['question_id'] as String? ?? '',
      questionPreview: json['question_preview'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      kpId: json['kp_id'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      resolved: (json['resolved'] as num?)?.toInt() ?? 0,
      reviewCorrectCount: (json['review_correct_count'] as num?)?.toInt() ?? 0,
    );
  }

  static List<ErrorRecord> listFromJson(Map<String, dynamic> json) {
    final items = json['errors'] as List<dynamic>? ?? const [];
    return items
        .map((item) => ErrorRecord.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }
}
