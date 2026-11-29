# Cairn — MVP UX Screen Map

**Status:** Proposed implementation baseline, approved to proceed on `Cairn-firebase-integration`.
**Product source:** `docs/PRODUCT_SPEC.md`
**Scope:** Core loop only. This document defines navigation and user journeys; it does not claim that any listed capability is already implemented or backend-ready.

## 1. Product navigation

The authenticated application has five persistent destinations:

| Destination | Purpose | Primary content |
|---|---|---|
| Home | Show the user's current context and next useful action | Profile completion, pending requests, team/project status, upcoming milestone, next action |
| Teams | Form and manage teams | Discover, My Teams, team detail, create team, creator-side join requests |
| Project | Execute a started project | Project overview, locked brief, tasks/milestones, team chat, submission, evaluation when available |
| Growth | Turn evidence into a practical development plan | Verified strengths, evidence gaps, skill recommendations, next challenge |
| Profile | Maintain a professional identity and inspect proof | Public profile fields, tracks, self-reported skills, verified skills, evidence history |

The bottom navigation remains available inside the authenticated shell. Detail flows are pushed within the shell and return to their originating context.

### Context rules

- Home is contextual; it must not display demo teams, invented progress, or marketplace promotions.
- Teams has separate **Discover** and **My Teams** views. Profile fit is advisory only and never blocks a join request.
- Project shows a purposeful empty state when the user has no active project. It must not silently select a demo project.
- If a user belongs to multiple teams with active projects, Project needs an explicit project/team selector. Membership must not be represented by a single global `activeTeam` assumption.
- Growth separates self-reported skills from evidence-backed assessments and explains the source of every verified claim.
- Profile editing changes self-reported profile data only; it cannot directly write verified skill levels or evaluation results.

## 2. Entry and profile setup

| Screen / flow | Responsibility | Key actions |
|---|---|---|
| Onboarding | Explain the core promise and workflow; optional to revisit | Continue, Sign in |
| Sign up | Create an authenticated account | Validate fields, create account, handle errors |
| Sign in | Restore an existing account | Authenticate, handle errors |
| Password reset | Request a real reset email | Submit email, show truthful request state |
| Profile setup | Collect name, headline, tracks, and track-associated self-reported skills | Save progress, edit later, finish setup |

OAuth providers are not shown as active options until real provider authentication is configured. No success message may be shown for a local-only placeholder.

## 3. Teams journey

| Screen | Responsibility | Key actions |
|---|---|---|
| Teams — Discover | Browse open teams and search/filter | Open team detail, request to join |
| Teams — My Teams | List teams the user created or joined | Open team detail, see role and lifecycle state |
| Team Detail | Explain team purpose, members, capacity, status, and fit context | Request/withdraw join request; creator manages team |
| Create Team | Create a recruiting team | Set name, description, capacity; no required-track gate |
| Join Requests | Creator reviews applicants for their own team | Inspect applicant profile, accept or decline |

Join Requests is a contextual management view reachable from the relevant Team Detail, not a global destination. Applicant records must be scoped to that team and current creator.

### Team lifecycle

`recruiting → ready → generating_brief → active → submitted → evaluated → archived`

- Creating a team never starts a project.
- Requesting to join never grants membership.
- Only the creator can accept/decline requests and explicitly start the project.
- Accepting a request must enforce capacity and membership uniqueness atomically on the backend.
- A user can be a member of more than one team. The Project tab selects among their active projects rather than relying on a single app-wide team pointer.

## 4. Project journey

Project is a contextual workspace, not a collection of unrelated global screens.

| Workspace section | Responsibility | Key actions |
|---|---|---|
| Overview | Current status, deadline, progress, milestones, team members | Navigate to project work |
| Brief | Locked scope, requirements, acceptance criteria, constraints, expected evidence | Read and reference the authoritative brief |
| Tasks & Milestones | Work allocation and progress | Create/update permitted tasks, assign owners, track dependencies |
| Team Chat | Persistent project-scoped collaboration | Send messages; invoke assistant only on explicit `@Cairn` mention |
| Submission | Submit repository/demo/artifacts and supporting evidence | Validate required fields and submit |
| Evaluation | Show team and individual results after evaluation exists | Inspect evidence, rationale, confidence, and request reassessment |

- Project start creates a profile snapshot and generation request; it does not immediately show a hard-coded brief.
- The generated brief must pass schema and feasibility validation before being locked.
- The deadline is fixed after project start and shown with its timezone.
- Chat and assistant context are restricted to the selected project and its team.
- A submission checklist is not itself proof of completed work.
- Evaluation is hidden or shown as pending until a trusted evaluation exists. No fabricated score or contribution percentage is displayed.
- Evaluation has a team result and a separate private result for each member. A member can inspect their own contribution, evidence, rationale, and appeal path; they cannot inspect another member's private score.
- Team-level failure or a missed deadline must not be copied as a penalty to every member. Individual attribution must account for assigned responsibilities, reassignments, blockers, and actual evidence.
- A member who neglected their own agreed work may receive an individual delivery/reliability penalty; teammates who fulfilled their responsibilities are protected from that penalty.
- One missed task does not automatically lower verified technical skill levels.

## 5. Growth and Profile

### Growth
- Demonstrated strengths with links to evidence.
- Skills needing more evidence or reassessment.
- Prioritized recommendations with a reason and a practical next challenge.
- Market claims are excluded until dated, traceable sources exist.

### Profile
- Identity and professional summary.
- Tracks and self-reported skills, clearly labelled.
- Verified skills and their evidence history, when available.
- Project participation and individual evaluation history.
- Profile visibility and edit controls.

A self-reported slider or user edit must never silently become a verified level. Inactivity alone must not reduce a skill level.

## 6. Global supporting screens

- Notifications: real user-scoped events only.
- Settings: account, privacy, notification preferences, sign-out.
- Empty, loading, error, offline, permission-denied, and retry states are reusable components within the relevant feature.
- Signed-out UI is controlled by the authentication gate rather than a normal authenticated route.
- Deadline missed is a project status/state, not a standalone product destination.

## 7. Deferred modules

Keep existing code available for later review, but remove these modules from MVP navigation and acceptance scope:
- Mentors and paid bookings.
- Competitions.
- Company projects and hiring marketplace.
- Academy administration.
- Plans, subscriptions, and billing.
- Standalone Study module.

Useful learning recommendations may appear inside Growth. Do not build parallel marketplace or learning systems before the core team-to-evidence loop works.

## 8. UX acceptance criteria

1. A new account sees no seeded teams, join requests, tasks, messages, or evaluations.
2. Every screen identifies the current user/team/project context and handles missing context safely.
3. A join request is visible only to its applicant and the relevant team's authorized creator.
4. Team creation, request, approval, readiness, and project start are distinct actions and states.
5. A user can navigate among multiple team memberships without state leaking between teams or projects.
6. Project content is derived from a persisted project record and its locked brief, not global demo constants.
7. `@Cairn` is never invoked for messages without an explicit mention.
8. Submission and evaluation clearly distinguish user-provided claims from verified evidence.
9. Loading, empty, error, offline, and permission states are designed for each core journey.
10. Deferred modules are not presented as working features.

## 9. Implementation boundary

This is a screen and journey baseline, not approval to preserve the current architecture. Before UI implementation, the next design artifact must define:
- Feature ownership and navigation contracts.
- Domain entities and lifecycle invariants.
- Repository interfaces and Firebase data ownership.
- Firestore security rules and trusted server operations.
- State isolation and loading/error behavior.
- Test cases for each journey and authorization boundary.

No implementation should be described as complete until the corresponding tests pass and the flow is exercised in the Android emulator.
