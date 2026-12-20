class VariantGradeResult {
  const VariantGradeResult({
    required this.correct,
    required this.status,
    this.expectedAnswer = '',
    this.prompt = '',
  });

  final bool correct;
  final String status;
  final String expectedAnswer;
  final String prompt;

  factory VariantGradeResult.fromJson(Map<String, dynamic> json) {
    return VariantGradeResult(
      correct: json['correct'] == true,
      status: json['status'] as String? ?? '',
      expectedAnswer: json['expected_answer'] as String? ?? '',
      prompt: json['prompt'] as String? ?? '',
    );
  }
}
