/// A DeepTutor skill tagged `teaching` — a teaching-method the student can
/// pick for a lesson (e.g. 苏格拉底式提问 / 逐步推导 / 错题精讲 / 费曼检验).
///
/// The skill's `name` is what a turn's `skills` field carries.
class TeachingSkill {
  const TeachingSkill({
    required this.id,
    required this.name,
    this.description = '',
  });

  final String id;
  final String name;
  final String description;
}
