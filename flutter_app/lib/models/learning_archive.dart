class ArchiveItem {
  const ArchiveItem({
    required this.canonicalId,
    required this.name,
    required this.mastery,
    required this.level,
  });

  final String canonicalId;
  final String name;
  final double mastery;
  final String level;
}

class LearningArchive {
  const LearningArchive({required this.items});

  final List<ArchiveItem> items;

  factory LearningArchive.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] as Map? ?? const {};
    final heatmap = json['heatmap'] as Map? ?? const {};
    final items = <ArchiveItem>[];
    summary.forEach((key, value) {
      final row = Map<String, dynamic>.from(value as Map);
      items.add(
        ArchiveItem(
          canonicalId: '$key',
          name: row['canonical_name'] as String? ?? '$key',
          mastery: (row['overall_mastery'] as num?)?.toDouble() ?? 0,
          level: '${heatmap[key] ?? ''}',
        ),
      );
    });
    return LearningArchive(items: items);
  }
}
