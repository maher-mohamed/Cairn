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

### P1 — Team lifecycle is now represented in the prototype, but remains local-only

The `Cairn-final` branch now models the agreed sequence in local app state:
- Create a recruiting team without choosing missing skills or generating a brief.
- Any user can request to join an open team; the request does not auto-join them.
- The creator can review requests, accept a matching demo request, and explicitly start the project.
- The teams directory labels profile fit as advisory and states that all tech tracks may request to join.

Remaining gaps:
- The lifecycle is still in-memory and does not support real multi-user collaboration.
- Demo join requests are seeded locally, not created by real users.
- Team capacity, duplicate requests, authorization, and membership updates need transactional backend enforcement.
- Project start currently creates a static demo brief and a fixed 21-day preview schedule; it is not AI-generated.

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

### P1 — Skill organization improved; skill verification is still missing

The `Cairn-final` branch now supports custom technology tracks and associates each self-reported skill with a selected track. The same skill can be recorded independently under more than one track.

Remaining gaps:
- Members can still adjust their own self-reported level; this is not evidence-backed.
- There is no skill-specific rubric, evidence history, reassessment state, or appeal flow.
- The existing strength/gap calculation is a simple threshold, not a verified assessment.

### P1 — @Cairn is mention-only in the prototype; live AI is not connected

The `Cairn-final` branch now only triggers its clearly labelled local preview response when a message explicitly mentions @Cairn, with tests for both mentioned and unmentioned messages. The response is canned, not a live model call, and has no persisted project-scoped context.

### P1 — Market claims were removed; sourced market intelligence is not connected

The `Cairn-final` branch removes the unsupported hard-coded hiring/demand percentages and shows a transparent placeholder. A future Market Pulse needs dated, traceable sources.

## Additional engineering gaps

- A repository CI workflow is now present; its first successful full run is still pending.
- The central app state mixes profile, team, project, chat, notification, and marketplace concerns.
- Domain algorithms are deterministic placeholders and need clear contracts before backend replacement.
- There are no integration tests for authentication, Firestore security, team membership, project lifecycle, or evidence submission.
- The Android package ID in `refactor-domain` was still `com.example.cairn`. The `Cairn-final` branch aligns it to `com.cairn.app` and moves MainActivity to the matching Kotlin package.
- The submission/review screens now label checklist-based scores and contribution splits as demo values; they are still not evidence-based evaluations.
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
