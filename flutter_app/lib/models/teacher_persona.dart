class TeacherPersona {
  const TeacherPersona({
    required this.id,
    required this.name,
    this.description = '',
    this.subjects = const [],
    this.tone = '',
  });

  final String id;
  final String name;
  final String description;
  final List<String> subjects;
  final String tone;

  factory TeacherPersona.fromJson(Map<String, dynamic> json) {
    return TeacherPersona(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      subjects: (json['subjects'] as List<dynamic>? ?? const [])
          .map((item) => '$item')
          .toList(),
      tone: json['tone'] as String? ?? '',
    );
  }

  static List<TeacherPersona> listFromJson(Map<String, dynamic> json) {
    final items = json['presets'] as List<dynamic>? ?? const [];
    return items
        .map(
          (item) => TeacherPersona.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }
}
