import '../models/user_skill.dart';

/// Pure helpers that split a skill list into strengths and gaps.
class SkillAnalysis {
  const SkillAnalysis._();

  /// Skills at or above the strength threshold, strongest first.
  static List<UserSkill> strengths(Iterable<UserSkill> skills) {
    return skills.where((s) => s.isStrength).toList()
      ..sort((a, b) => b.level.compareTo(a.level));
  }

  /// Skills below the strength threshold, weakest first.
  static List<UserSkill> gaps(Iterable<UserSkill> skills) {
    return skills.where((s) => !s.isStrength).toList()
      ..sort((a, b) => a.level.compareTo(b.level));
  }
}
