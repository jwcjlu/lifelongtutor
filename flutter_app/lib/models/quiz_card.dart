import 'stream_event.dart';

class QuizOption {
  const QuizOption({required this.label, required this.body});

  final String label;
  final String body;
}

class QuizCard {
  const QuizCard({
    required this.questionId,
    required this.prompt,
    this.questionType = '',
    this.options = const [],
  });

  final String questionId;
  final String prompt;
  final String questionType;
  final List<QuizOption> options;

  static QuizCard? fromEvent(StreamEvent event) {
    if (event.type != 'tool_result' && event.type != 'tool_call') {
      return null;
    }
    final raw = _extractCard(event.metadata);
    if (raw == null) {
      return null;
    }
    final options = (raw['options'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map(
          (item) => QuizOption(
            label: '${item['label'] ?? ''}',
            body: '${item['body'] ?? ''}',
          ),
        )
        .toList();
    final questionId = '${raw['question_id'] ?? ''}';
    final prompt = '${raw['prompt'] ?? ''}';
    if (questionId.isEmpty || prompt.isEmpty) {
      return null;
    }
    return QuizCard(
      questionId: questionId,
      prompt: prompt,
      questionType: '${raw['question_type'] ?? ''}',
      options: options,
    );
  }

  static Map<String, dynamic>? _extractCard(Map<String, dynamic> metadata) {
    final nested = metadata['tool_metadata'];
    if (nested is Map && nested['mastery_question'] is Map) {
      return Map<String, dynamic>.from(nested['mastery_question'] as Map);
    }
    if (metadata['mastery_question'] is Map) {
      return Map<String, dynamic>.from(metadata['mastery_question'] as Map);
    }
    return null;
  }
}

class GradeResult {
  const GradeResult({
    required this.questionId,
    required this.isCorrect,
    this.explanation = '',
    this.feedback = '',
  });

  final String questionId;
  final bool? isCorrect;
  final String explanation;
  final String feedback;

  static GradeResult? fromEvent(StreamEvent event) {
    final nested = event.metadata['tool_metadata'];
    Map<String, dynamic>? raw;
    if (nested is Map && nested['mastery_grade'] is Map) {
      raw = Map<String, dynamic>.from(nested['mastery_grade'] as Map);
    } else if (event.metadata['mastery_grade'] is Map) {
      raw = Map<String, dynamic>.from(event.metadata['mastery_grade'] as Map);
    }
    if (raw == null) {
      return null;
    }
    return GradeResult(
      questionId: '${raw['question_id'] ?? ''}',
      isCorrect: raw['is_correct'] as bool?,
      explanation: '${raw['explanation'] ?? ''}',
      feedback: '${raw['feedback'] ?? ''}',
    );
  }
}
