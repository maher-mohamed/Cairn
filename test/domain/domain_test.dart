import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cairn/data/cairn_demo_data.dart';
import 'package:cairn/domain/learning_engine.dart';
import 'package:cairn/domain/review_scorer.dart';
import 'package:cairn/domain/skill_analysis.dart';
import 'package:cairn/domain/team_matcher.dart';
import 'package:cairn/state/cairn_app_state.dart';

TeamItem _team({
  String track = 'Backend',
  int matchPercent = 80,
  List<String> needs = const ['Needs Docker'],
}) {
  return TeamItem(
    id: 't1',
    name: 'Test team',
    track: track,
    level: 'Intermediate',
    currentMembers: 2,
    maxMembers: 4,
    matchPercent: matchPercent,
    needs: needs,
    members: const [
      TeamMember(
        name: 'Sara',
        letter: 'S',
        color: Color(0xFF3B82F6),
        role: 'Backend',
      ),
    ],
    skillGapCovered: 80,
    levelFit: 80,
    availableHours: 80,
    aiReason: 'test',
  );
}

void main() {
  group('SkillAnalysis', () {
    const skills = [
      UserSkill(name: 'Dart', level: 80),
      UserSkill(name: 'Docker', level: 20),
      UserSkill(name: 'SQL', level: 59),
      UserSkill(name: 'Python', level: 60),
    ];

    test('strengths are >= 60, strongest first', () {
      final names = SkillAnalysis.strengths(skills).map((s) => s.name);
      expect(names, ['Dart', 'Python']);
    });

    test('gaps are < 60, weakest first', () {
      final names = SkillAnalysis.gaps(skills).map((s) => s.name);
      expect(names, ['Docker', 'SQL']);
    });
  });

  group('LearningEngine', () {
    test('weak skills come first and high priority under 40', () {
      final recs = LearningEngine.recommend(
        skills: const [
          UserSkill(name: 'Docker', level: 20),
          UserSkill(name: 'SQL', level: 50),
        ],
        tracks: const [],
      );
      expect(recs.map((r) => r.title), ['Docker', 'SQL']);
      expect(recs[0].isHighPriority, isTrue);
      expect(recs[1].priority, 'Medium');
      expect(recs[0].rank, 1);
      expect(recs[1].rank, 2);
    });

    test('suggests track skills the user lacks, never duplicates', () {
      final recs = LearningEngine.recommend(
        skills: const [UserSkill(name: 'Docker', level: 90)],
        tracks: const ['Backend'],
      );
      final titles = recs.map((r) => r.title).toList();
      expect(titles, isNot(contains('Docker')));
      expect(titles, contains('Testing'));
    });

    test('never returns more than the maximum', () {
      final recs = LearningEngine.recommend(
        skills: const [],
        tracks: const ['Backend', 'Frontend', 'Mobile'],
      );
      expect(recs.length, LearningEngine.maxResults);
    });

    test('falls back to level-up when all skills are strong', () {
      final recs = LearningEngine.recommend(
        skills: const [
          UserSkill(name: 'Dart', level: 90),
          UserSkill(name: 'Go', level: 70),
        ],
        tracks: const [],
      );
      expect(recs.first.title, 'Go');
      expect(recs.first.priority, 'Level up');
    });

    test('empty profile gives no recommendations', () {
      expect(
        LearningEngine.recommend(skills: const [], tracks: const []),
        isEmpty,
      );
    });
  });

  group('TeamMatcher', () {
    test('base score is team score minus 4 with no overlap', () {
      final score = TeamMatcher.matchPercent(
        team: _team(matchPercent: 80, needs: const ['Needs Rust']),
        skills: const [],
        tracks: const [],
      );
      expect(score, 76);
    });

    test('track and skill overlap add bonuses', () {
      final score = TeamMatcher.matchPercent(
        team: _team(matchPercent: 80),
        skills: const [UserSkill(name: 'Docker', level: 70)],
        tracks: const ['Backend'],
      );
      expect(score, 80 - 4 + 3 + 4);
    });

    test('result is clamped to 55..99', () {
      expect(
        TeamMatcher.matchPercent(
          team: _team(matchPercent: 10),
          skills: const [],
          tracks: const [],
        ),
        55,
      );
      expect(
        TeamMatcher.matchPercent(
          team: _team(matchPercent: 99),
          skills: const [UserSkill(name: 'Docker', level: 90)],
          tracks: const ['Backend'],
        ),
        99,
      );
    });
  });

  group('ReviewScorer', () {
    test('all requirements met gives the top test score', () {
      final r = ReviewScorer.score(
        projectTitle: 'P',
        metCount: 6,
        totalCount: 6,
      );
      expect(r.briefMatch, 100);
      expect(r.testsScore, 86);
      expect(r.score, lessThanOrEqualTo(9.8));
      expect(r.score, greaterThanOrEqualTo(5.0));
    });

    test('nothing met stays inside the score bounds', () {
      final r = ReviewScorer.score(
        projectTitle: 'P',
        metCount: 0,
        totalCount: 6,
      );
      expect(r.briefMatch, 0);
      expect(r.testsScore, 68);
      expect(r.score, greaterThanOrEqualTo(5.0));
    });

    test('zero total does not divide by zero', () {
      final r = ReviewScorer.score(
        projectTitle: 'P',
        metCount: 0,
        totalCount: 0,
      );
      expect(r.briefMatch, 0);
    });
  });

  group('CairnAppState', () {
    test('production state does not seed demo teams or join requests', () {
      final state = CairnAppState();
      addTearDown(state.dispose);

      expect(state.teams, isEmpty);
      expect(state.joinRequests, isEmpty);
      expect(state.notifications, isEmpty);
    });

    test('resetForSignedOut clears all account-scoped state', () {
      final state = CairnAppState(seedDemoData: true);
      addTearDown(state.dispose);

      state.updateProfile(name: 'Account One', email: 'one@example.com');
      state.toggleTrack('Backend');
      state.addSkill('Dart', track: 'Backend');
      state.createTeam(name: 'Private team', size: 4);
      state.sendChatMessage('Private project note', simulateReply: false);
      state.toggleSubmissionCheck(0);

      state.resetForSignedOut();

      expect(state.userName, isEmpty);
      expect(state.email, isEmpty);
      expect(state.selectedTracks, isEmpty);
      expect(state.skills, isEmpty);
      expect(state.teams, isEmpty);
      expect(state.activeTeam, isNull);
      expect(state.joinRequests, isEmpty);
      expect(state.chatMessages, isEmpty);
      expect(state.tasks, isEmpty);
      expect(state.submittedChecks.every((value) => !value), isTrue);
      expect(state.notifications, isEmpty);
    });

    test('addSkill ignores blanks and duplicates, clamps level', () {
      final state = CairnAppState();
      addTearDown(state.dispose);
      state.addSkill('  ');
      state.addSkill('Dart', initialLevel: 500);
      state.addSkill('dart');
      expect(state.skills.length, 1);
      expect(state.skills.first.level, 100);
    });

    test('cycleTaskStatus ignores out-of-range indexes', () {
      final state = CairnAppState();
      addTearDown(state.dispose);
      state.cycleTaskStatus(3);
      state.cycleTaskStatus(-1);
      expect(state.tasks, isEmpty);
    });

    test('the same skill can be tracked independently in multiple tracks', () {
      final state = CairnAppState();
      addTearDown(state.dispose);

      state.addSkill('Python', track: 'Backend');
      state.addSkill('Python', track: 'Data Science');
      state.setSkillLevel('Python', 80, track: 'Backend');

      expect(state.skills, hasLength(2));
      expect(
        state.skills.firstWhere((skill) => skill.track == 'Backend').level,
        80,
      );
      expect(
        state.skills.firstWhere((skill) => skill.track == 'Data Science').level,
        35,
      );

      state.removeSkill('Python', track: 'Backend');
      expect(state.skills, hasLength(1));
      expect(state.skills.single.track, 'Data Science');
    });

    test('creating a team does not start a project or generate a brief', () {
      final state = CairnAppState();
      addTearDown(state.dispose);

      final team = state.createTeam(name: 'Inventory Pulse', size: 4);

      expect(state.activeTeam?.id, team.id);
      expect(state.isTeamCreator(team.id), isTrue);
      expect(state.hasActiveProject, isFalse);
      expect(state.briefRequirements, isEmpty);
      expect(team.needs, isEmpty);
    });

    test('any open team can receive a join request without auto-joining', () {
      final state = CairnAppState();
      addTearDown(state.dispose);
      final team = CairnDemoData.teams.first;

      expect(state.requestToJoin(team), isTrue);
      expect(state.hasRequestedToJoin(team.id), isTrue);
      expect(state.activeTeam, isNull);
      expect(state.hasActiveProject, isFalse);
    });

    test('creator approval adds a member and enables explicit project start', () {
      final state = CairnAppState(seedDemoData: true);
      addTearDown(state.dispose);
      final team = state.createTeam(name: 'Inventory Pulse', size: 4);
      final requestIndex = state.joinRequests.indexWhere(
        (request) => request.teamName.toLowerCase() == team.name.toLowerCase(),
      );

      expect(requestIndex, greaterThanOrEqualTo(0));
      state.updateJoinRequestStatus(requestIndex, 'Accepted');

      expect(state.activeTeam?.currentMembers, 2);
      expect(state.startProjectForActiveTeam(), isTrue);
      expect(state.hasActiveProject, isTrue);
      expect(state.briefRequirements, isNotEmpty);
    });

    test('Cairn does not reply unless explicitly mentioned', () async {
      final state = CairnAppState();
      addTearDown(state.dispose);

      state.sendChatMessage('Can someone check the deadline?');
      await Future<void>.delayed(const Duration(milliseconds: 650));

      expect(state.chatMessages, hasLength(1));
      expect(state.chatMessages.single.isAi, isFalse);
    });

    test('Cairn replies when explicitly mentioned', () async {
      final state = CairnAppState();
      addTearDown(state.dispose);

      state.sendChatMessage('@Cairn help me identify blockers');
      await Future<void>.delayed(const Duration(milliseconds: 650));

      expect(state.chatMessages, hasLength(2));
      expect(state.chatMessages.last.isAi, isTrue);
      expect(state.chatMessages.last.sender, 'Cairn AI · Preview');
    });

    test('submitting a project adds one review and replaces on resubmit', () {
      final state = CairnAppState();
      addTearDown(state.dispose);
      state.submitProjectForReview(repoLink: 'a', demoLink: 'b');
      state.submitProjectForReview(repoLink: 'a', demoLink: 'b');
      expect(state.verifiedReviews.length, 1);
      expect(state.unreadNotificationCount, greaterThan(0));
    });
  });
}
