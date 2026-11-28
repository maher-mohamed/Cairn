# Repository Audit — Cairn

**Audit target:** GitHub branch `refactor-domain`, used as the starting point for `Cairn-final`.
**Important scope note:** This audit covers the committed remote repository only. It does not inspect files that exist only on a developer's computer.

## Executive summary

The repository is a Flutter UI prototype with a substantial set of screens and a small deterministic domain layer. It is a useful foundation, but it is not yet a production MVP. The most important gap is that the visible product flows are largely simulated in in-memory state; the remote branch does not contain the Firebase work previously tested locally.

## What exists in the remote branch

- Flutter/Dart application with a dark Cairn theme and reusable widgets.
- 32 screen files under `lib/screens`.
- Central `CairnAppState` based on `ChangeNotifier` and `InheritedNotifier`.
- Demo data for teams, mentors, company projects, notifications, join requests, milestones, tasks, and chat.
- Pure domain helpers: `LearningEngine`, `ReviewScorer`, `SkillAnalysis`, and `TeamMatcher`.
- Domain unit tests and a widget test.
- Proprietary All Rights Reserved license.
- The `refactor-domain` branch adds domain/model files and domain tests compared with `main`.

## Critical findings

### P0 — Remote Firebase work is not present

The remote branch currently has:
- No Firebase dependencies in `pubspec.yaml`.
- No Firebase initialization in `lib/main.dart`.
- No committed `lib/firebase_options.dart`.
- No committed Firestore/Auth repository layer or Auth state gate.
- No Firebase-backed sign-up/sign-in in the remote auth screens.

The separate `setup/firebase-foundation` branch contains the Android application ID/package change, but its diff against `main` does not include Firebase Dart dependencies or application data integration. The open PR #1 covers Android package identity only.

**Action required:** sync the tested local Firebase changes to GitHub before integrating them into the final application branch. Do not fabricate Firebase configuration or replace the locally tested setup with guessed values.

### P0 — Authentication screens are demo-only

- Sign-up and sign-in use prefilled demo values.
- The handlers update local app state and navigate without authenticating.
- Google/GitHub buttons call the same local handler rather than OAuth.
- Password reset displays a success message without sending a reset request.

These controls must be connected to real authentication or explicitly disabled/labelled as unavailable in a demo build. They must not imply account security that does not exist.

### P0 — App data is volatile and shared in memory

Most product data lives in one in-memory `CairnAppState`. It is seeded from `CairnDemoData` and is lost on restart. There is no remote persistence or authorization boundary in the committed code.

### P1 — Team lifecycle does not match the agreed product

- The create-team screen asks the creator to select missing skills, but the product decision is that creators do not define required skills.
- `createTeamAndBrief` immediately creates an active project and a brief. The agreed flow is: create a recruiting team → receive join requests → creator accepts members → creator marks team ready → analyze all accepted profiles → generate brief.
- `joinTeam` immediately sets the active project and generates tasks instead of creating a join request.
- The teams directory headline describes teams as missing a skill the user has, implying skill-based eligibility. Any member should be able to request to join any open team; match information can be advisory only.

### P1 — Project brief and deadline are static

- Brief requirements are a fixed demo list.
- Project title, goal, tasks, milestones, and deadline are generated with local constants.
- The brief does not yet model full acceptance criteria, explicit scope boundaries, role-specific learning challenges, dependencies, or validated schedule estimates.
- There is no real AI provider/backend integration.

### P1 — Evaluation is not evidence-based

- The submit screen lets a member manually tick requirements.
- `ReviewScorer` derives a score from the number of checked boxes and fixed constants.
- Review contribution percentages are hard-coded.
- The review screen presents simulated results as an AI review/verified contribution.

This must be clearly treated as demo data until a real evidence pipeline exists. A checkbox or project-level result is not proof of an individual's skill.

### P1 — Skill levels are self-entered, not verified

- Skills are stored as a name and 0–100 value.
- Members can change their own skill level directly.
- There is no track association, skill-specific rubric, evidence history, reassessment state, or appeal flow.
- The existing strength/gap calculation is a simple threshold, not a verified assessment.

### P1 — @Cairn behavior differs from the product decision

The current state automatically simulates a response to ordinary messages. The agreed behavior is mention-only: @Cairn responds only when explicitly mentioned, with project-scoped context.

### P1 — Insights include unsupported market claims

The Insights screen contains hard-coded hiring/demand percentages without dated sources. These must be removed or replaced by dated, traceable market evidence before users see them as facts.

## Additional engineering gaps

- No repository CI workflow was present at audit time.
- The central app state mixes profile, team, project, chat, notification, and marketplace concerns.
- Domain algorithms are deterministic placeholders and need clear contracts before backend replacement.
- There are no integration tests for authentication, Firestore security, team membership, project lifecycle, or evidence submission.
- The Android package ID in `refactor-domain` was still `com.example.cairn`. The `Cairn-final` branch aligns it to `com.cairn.app` and moves MainActivity to the matching Kotlin package.
- Release signing still uses the debug signing config; production release signing must be configured before store submission.

## Validation status

No local Flutter SDK/build environment is available through the connected repository session, and repository files cannot be compiled merely by reading them. A GitHub Actions workflow is now configured to run `flutter analyze` and `flutter test`, but no successful run has been observed yet. Until it succeeds, the branch must be described as **not yet build-verified**.

## Recommended order of work

1. Bring the locally tested Firebase changes into the remote repository.
2. Establish a green Flutter CI baseline.
3. Separate auth/profile/team/project repositories from presentation state.
4. Implement the correct team lifecycle and authorization rules.
5. Implement the structured project brief contract and deadline validation.
6. Add GitHub and role-appropriate evidence integrations.
7. Implement explainable team and individual evaluation.
8. Add evidence-backed skill progression and Insights.
9. Revisit optional modules (mentors, academy, competitions, company projects, plans) after the core loop works.
