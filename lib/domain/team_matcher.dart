import '../data/cairn_demo_data.dart';
import '../models/user_skill.dart';

/// Scores how well a team fits a user. Pure, so it is easy to test.
class TeamMatcher {
  const TeamMatcher._();

  static const int minScore = 55;
  static const int maxScore = 99;

  static int matchPercent({
    required TeamItem team,
    required Iterable<UserSkill> skills,
    required Iterable<String> tracks,
  }) {
    var bonus = 0;
    for (final track in tracks) {
      if (track.toLowerCase().contains(team.track.toLowerCase()) ||
          (team.track == 'Data' && track == 'Data & AI')) {
        bonus += 3;
      }
    }
    for (final need in team.needs) {
      final cleanNeed = need.replaceFirst('Needs ', '').toLowerCase();
      for (final skill in skills) {
        final name = skill.name.toLowerCase();
        if (skill.level >= 50 &&
            (cleanNeed.contains(name) || name.contains(cleanNeed))) {
          bonus += 4;
        }
      }
    }
    return (team.matchPercent - 4 + bonus).clamp(minScore, maxScore);
  }
}
