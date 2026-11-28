/// A skill on the user's profile, rated 0..100.
class UserSkill {
  const UserSkill({
    required this.name,
    required this.level,
  });

  /// Skills at or above this level count as strengths.
  static const int strengthThreshold = 60;

  final String name;
  final int level; // 0..100

  String get label {
    if (level >= 72) return 'Advanced';
    if (level >= 45) return 'Intermediate';
    return 'Beginner';
  }

  bool get isStrength => level >= strengthThreshold;

  UserSkill copyWith({String? name, int? level}) => UserSkill(
        name: name ?? this.name,
        level: level ?? this.level,
      );
}
