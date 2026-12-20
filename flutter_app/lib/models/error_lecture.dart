class ErrorLectureStep {
  const ErrorLectureStep({
    required this.order,
    required this.stepType,
    required this.instruction,
    required this.content,
  });

  final int order;
  final String stepType;
  final String instruction;
  final String content;

  factory ErrorLectureStep.fromJson(Map<String, dynamic> json) {
    return ErrorLectureStep(
      order: (json['order'] as num?)?.toInt() ?? 0,
      stepType: json['step_type'] as String? ?? '',
      instruction: json['instruction'] as String? ?? '',
      content: json['content'] as String? ?? '',
    );
  }
}

class ErrorLecture {
  const ErrorLecture({
    required this.questionId,
    required this.status,
    required this.questionPreview,
    required this.studentAnswer,
    required this.correctAnswer,
    required this.errorType,
    required this.steps,
    this.subject = '',
    this.strategy = '',
    this.variantPrompt = '',
    this.variantExpectedAnswer = '',
  });

  final String questionId;
  final String status;
  final String questionPreview;
  final String studentAnswer;
  final String correctAnswer;
  final String errorType;
  final String subject;
  final String strategy;
  final String variantPrompt;
  final String variantExpectedAnswer;
  final List<ErrorLectureStep> steps;

  factory ErrorLecture.fromJson(Map<String, dynamic> json) {
    final lecture = Map<String, dynamic>.from(json['lecture'] as Map? ?? json);
    final rawSteps = lecture['steps'] as List<dynamic>? ?? const [];
    final variant = Map<String, dynamic>.from(lecture['variant'] as Map? ?? const {});
    return ErrorLecture(
      questionId: json['question_id'] as String? ?? '',
      status: json['status'] as String? ?? '',
      questionPreview: lecture['question_preview'] as String? ?? '',
      studentAnswer: lecture['student_answer'] as String? ?? '',
      correctAnswer: lecture['correct_answer'] as String? ?? '',
      errorType: lecture['error_type'] as String? ?? '',
      subject: lecture['subject'] as String? ?? '',
      strategy: lecture['strategy'] as String? ?? '',
      variantPrompt: variant['prompt'] as String? ?? '',
      variantExpectedAnswer: variant['expected_answer'] as String? ?? '',
      steps: rawSteps
          .map((item) => ErrorLectureStep.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
    );
  }
}
