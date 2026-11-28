/// A self-reported or evidence-backed skill on the user's profile.
class UserSkill {
  const UserSkill({
    required this.name,
    required this.level,
    this.track,
  });

  /// Skills at or above this level count as strengths in the current preview.
  static const int strengthThreshold = 60;

  final String name;
  final int level; // 0..100; self-reported until evidence is attached.
  final String? track;

  String get label {
    if (level >= 72) return 'Advanced';
    if (level >= 45) return 'Intermediate';
    return 'Beginner';
  }

  bool get isStrength => level >= strengthThreshold;

  UserSkill copyWith({
    String? name,
    int? level,
    String? track,
  }) =>
      UserSkill(
        name: name ?? this.name,
        level: level ?? this.level,
        track: track ?? this.track,
      );
}
