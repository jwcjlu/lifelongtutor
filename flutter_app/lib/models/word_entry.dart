class WordEntry {
  const WordEntry({
    required this.id,
    required this.word,
    required this.subject,
    this.memoryStage = 'new',
    this.definition = '',
  });

  final String id;
  final String word;
  final String subject;
  final String memoryStage;
  final String definition;

  factory WordEntry.fromJson(Map<String, dynamic> json) {
    return WordEntry(
      id: json['id'] as String? ?? '',
      word: json['word'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      memoryStage: json['memory_stage'] as String? ?? 'new',
      definition: json['definition'] as String? ?? '',
    );
  }

  static List<WordEntry> listFromJson(Map<String, dynamic> json) {
    final items = json['words'] as List<dynamic>? ?? const [];
    return items
        .map((item) => WordEntry.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }
}
