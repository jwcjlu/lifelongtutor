class Textbook {
  const Textbook({
    required this.id,
    required this.name,
    required this.subject,
    required this.grade,
    required this.semester,
    required this.publisher,
    required this.units,
    required this.knowledgePoints,
    this.description = '',
  });

  final String id;
  final String name;
  final String subject;
  final int grade;
  final String semester;
  final String publisher;
  final int units;
  final int knowledgePoints;
  final String description;

  factory Textbook.fromJson(Map<String, dynamic> json) {
    return Textbook(
      id: json['id'] as String,
      name: json['name'] as String,
      subject: json['subject'] as String,
      grade: (json['grade'] as num).toInt(),
      semester: json['semester'] as String? ?? '',
      publisher: json['publisher'] as String? ?? '',
      units: (json['units'] as num?)?.toInt() ?? 0,
      knowledgePoints: (json['knowledge_points'] as num?)?.toInt() ?? 0,
      description: json['description'] as String? ?? '',
    );
  }

  static List<Textbook> listFromJson(Map<String, dynamic> json) {
    final items = json['textbooks'] as List<dynamic>? ?? const [];
    return items
        .map((item) => Textbook.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }
}

class KnowledgePointSummary {
  const KnowledgePointSummary({required this.id, required this.name});

  final String id;
  final String name;

  factory KnowledgePointSummary.fromJson(Map<String, dynamic> json) {
    return KnowledgePointSummary(
      id: (json['kp_id'] ?? json['id'] ?? '') as String,
      name: json['name'] as String? ?? '',
    );
  }
}

class TextbookModule {
  const TextbookModule({
    required this.id,
    required this.name,
    required this.order,
    this.sourcePages = '',
    this.knowledgePoints = const [],
  });

  final String id;
  final String name;
  final int order;
  final String sourcePages;
  final List<KnowledgePointSummary> knowledgePoints;

  factory TextbookModule.fromJson(Map<String, dynamic> json) {
    final points = json['knowledge_points'] as List<dynamic>? ?? const [];
    return TextbookModule(
      id: json['id'] as String,
      name: json['name'] as String,
      order: (json['order'] as num?)?.toInt() ?? 0,
      sourcePages: json['source_pages'] as String? ?? '',
      knowledgePoints: points
          .map(
            (item) => KnowledgePointSummary.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }
}

class TextbookDetail {
  const TextbookDetail({required this.textbook, required this.modules});

  final Textbook textbook;
  final List<TextbookModule> modules;

  factory TextbookDetail.fromJson(Map<String, dynamic> json) {
    final modules = json['modules'] as List<dynamic>? ?? const [];
    return TextbookDetail(
      textbook: Textbook.fromJson(json),
      modules: modules
          .map(
            (item) => TextbookModule.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }
}

class EnrollResult {
  const EnrollResult({
    required this.pathId,
    required this.textbookId,
    required this.status,
    this.message = '',
  });

  final String pathId;
  final String textbookId;
  final String status;
  final String message;

  factory EnrollResult.fromJson(Map<String, dynamic> json) {
    return EnrollResult(
      pathId: json['path_id'] as String? ?? '',
      textbookId: json['textbook_id'] as String? ?? '',
      status: json['status'] as String? ?? '',
      message: json['message'] as String? ?? '',
    );
  }
}
