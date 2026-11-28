import '../models/learning_recommendation.dart';
import '../models/user_skill.dart';
import 'skill_analysis.dart';

/// Builds the "What to learn next" list from a user's skills and tracks.
///
/// Pure and deterministic, so it can be unit tested without Flutter.
/// This is the part a real recommendation backend will replace later.
class LearningEngine {
  const LearningEngine._();

  static const int maxResults = 4;

  static const Map<String, List<String>> trackSuggestions = {
    'Backend': ['Docker', 'Testing', 'FastAPI', 'PostgreSQL'],
    'Frontend': ['React', 'TypeScript', 'CSS Grid'],
    'Mobile': ['Flutter', 'Dart', 'State management'],
    'Data & AI': ['pandas', 'Machine learning', 'SQL'],
    'DevOps': ['Docker', 'CI/CD', 'Linux'],
    'UI design': ['Design systems', 'Figma', 'Accessibility'],
  };

  static List<LearningRecommendation> recommend({
    required List<UserSkill> skills,
    required Iterable<String> tracks,
  }) {
    final results = <LearningRecommendation>[];
    final seen = <String>{};

    // 1. Weak skills first.
    for (final skill in SkillAnalysis.gaps(skills)) {
      if (results.length >= maxResults) break;
      seen.add(skill.name.toLowerCase());
      final isHigh = skill.level < 40;
      results.add(
        LearningRecommendation(
          rank: results.length + 1,
          title: skill.name,
          priority: isHigh ? 'High' : 'Medium',
          isHighPriority: isHigh,
          description: describeSkill(skill.name, skill.level),
        ),
      );
    }

    // 2. Track skills the profile is missing.
    final owned = skills.map((s) => s.name.toLowerCase()).toSet();
    for (final track in tracks) {
      final suggestions = trackSuggestions[track] ?? const <String>[];
      for (final s in suggestions) {
        if (results.length >= maxResults) break;
        final key = s.toLowerCase();
        if (!seen.contains(key) && !owned.contains(key)) {
          seen.add(key);
          results.add(
            LearningRecommendation(
              rank: results.length + 1,
              title: s,
              priority: 'Medium',
              isHighPriority: false,
              description:
                  'Recommended for your $track track and active project requirements.',
            ),
          );
        }
      }
    }

    // 3. Fallback when every skill is already strong.
    if (results.isEmpty && skills.isNotEmpty) {
      final lowest = List<UserSkill>.from(skills)
        ..sort((a, b) => a.level.compareTo(b.level));
      for (final s in lowest.take(3)) {
        results.add(
          LearningRecommendation(
            rank: results.length + 1,
            title: s.name,
            priority: 'Level up',
            isHighPriority: false,
            description:
                'You are already solid (${s.level}%). One more shipped project takes you to mastery.',
          ),
        );
      }
    }

    return results;
  }

  static String describeSkill(String skillName, int level) {
    final lower = skillName.toLowerCase();
    if (lower.contains('docker')) {
      return 'Needed for your deploy task. Currently at $level% — 6 of 10 backend postings ask for it.';
    }
    if (lower.contains('test') || lower.contains('pytest')) {
      return 'Currently at $level%. Adding unit tests lifts your AI delivery score and code reliability.';
    }
    if (lower.contains('rest') || lower.contains('api')) {
      return 'Currently at $level%. You are close — building one more endpoint gets you to advanced.';
    }
    return 'Currently rated $level%. Practicing this closes a key gap for your selected tracks.';
  }
}
