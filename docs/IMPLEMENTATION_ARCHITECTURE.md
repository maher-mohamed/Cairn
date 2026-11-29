# Cairn — Implementation Architecture

**Status:** Architecture baseline for the MVP rebuild.
**Target branch:** `Cairn-firebase-integration`
**Related documents:** `PRODUCT_SPEC.md`, `FIRESTORE_DATA_MODEL.md`, `AI_SERVICE_CONTRACT.md`, `UX_SCREEN_MAP.md`.

This is an implementation plan, not a claim that the proposed services, collections, rules, or Cloud Functions are already deployed.

## 1. Architecture goals

1. Make every core flow persist across app restarts and devices.
2. Scope every read and write to the authenticated user, team, or project.
3. Keep business rules out of widgets and enforce security-sensitive rules on trusted backend services.
4. Keep self-reported skills separate from evidence-backed assessments.
5. Make team and project lifecycle transitions explicit and testable.
6. Keep the MVP small enough to finish and validate before optional modules return.

## 2. Proposed Flutter structure

Use feature-first organization with presentation, application, domain, and data boundaries. Avoid introducing a large framework migration as a prerequisite; the current `ChangeNotifier` / `InheritedNotifier` setup can host feature-specific controllers while the app is split incrementally.

```text
lib/
  app/
    cairn_app.dart
    app_router.dart
    auth_gate.dart
    app_scope.dart
  core/
    errors/
    result/
    firebase/
    theme/
    widgets/
    utils/
  features/
    auth/
      data/
      domain/
      application/
      presentation/
    profile/
      data/
      domain/
      application/
      presentation/
    teams/
      data/
      domain/
      application/
      presentation/
    projects/
      data/
      domain/
      application/
      presentation/
    tasks/
      data/
      domain/
      application/
      presentation/
    chat/
      data/
      domain/
      application/
      presentation/
    submissions/
      data/
      domain/
      application/
      presentation/
    evaluation/
      data/
      domain/
      application/
      presentation/
    growth/
      data/
      domain/
      application/
      presentation/
    notifications/
      data/
      domain/
      application/
      presentation/
```

Do not create empty abstractions for every folder immediately. Introduce a boundary when a real use case needs it. Shared domain entities must not import Flutter widgets or Firebase SDK types.

## 3. Dependency direction

- Presentation depends on application controllers/use cases and view models.
- Application coordinates domain rules and repository contracts.
- Domain contains entities, value objects, lifecycle rules, validation, and repository interfaces.
- Data implements repository contracts using Firebase Auth, Firestore, Cloud Functions, and approved external providers.
- Firebase SDK types and raw Firestore maps must not leak into widgets or domain entities.

A screen should request an action such as `CreateTeam` or `AcceptJoinRequest`; it must not directly construct Firestore writes.

## 4. Feature ownership and contracts

| Feature | Owns | Main repository boundary |
|---|---|---|
| Auth | Session, sign-in/up, password reset, account lifecycle | AuthRepository |
| Profile | Public/private profile fields, tracks, self-reported skills | ProfileRepository |
| Teams | Team discovery, membership, join requests, team lifecycle | TeamsRepository |
| Projects | Project state, locked brief, profile snapshot, deadline | ProjectsRepository |
| Tasks | Tasks, ownership, dependencies, milestones | TasksRepository |
| Chat | Project-scoped messages and @Cairn invocation state | ChatRepository + AssistantGateway |
| Submissions | Submission metadata and artifact references | SubmissionRepository |
| Evaluation | Team/individual assessments, evidence references, appeals | EvaluationRepository |
| Growth | Skill history and evidence-backed recommendations | GrowthRepository |
| Notifications | User-scoped notification records and read state | NotificationsRepository |

## 5. State and session isolation

- Replace the single all-domain `CairnAppState` with feature-scoped controllers. Do not let one controller own marketplace, auth, team, project, and profile data.
- The authenticated session owns a UID-scoped dependency scope. Repositories receive the current UID from a trusted session abstraction, not from arbitrary screen arguments.
- On sign-out or account change, dispose the old user scope and clear all feature caches before rendering another account.
- Every asynchronous load has explicit loading, data, empty, error, and retry states.
- Ignore stale async responses after a user changes or a screen's selected team/project changes.
- Do not swallow profile or data-loading errors and then render an apparently complete account.
- Project selection is explicit when the user has multiple active team projects; there is no global demo `activeTeam` singleton.

## 6. Firestore ownership and persistence

Use the proposed schema in `FIRESTORE_DATA_MODEL.md` as the starting point, subject to migration review.

Key ownership rules:
- User-editable profile fields and self-reported skills: owner may write.
- Team creation: authenticated creator; lifecycle and membership invariants validated server-side.
- Join request: applicant may create/withdraw their own request; creator may decide only for their team.
- Membership documents and member counts: trusted transaction/backend operation.
- Project start and brief locking: trusted backend operation after creator/readiness/capacity checks.
- Tasks and messages: current project members, with state/role restrictions.
- Submission metadata: authorized project member; server timestamp is authoritative.
- Evaluations, evidence records, verified skill summaries: trusted backend only.

Never rely on hiding a button as authorization. Firestore rules and callable/HTTP backend authorization must be tested independently.

## 7. Trusted backend boundaries

The Flutter app must not contain model-provider secrets or privileged GitHub credentials.

Use Cloud Functions or another authenticated trusted service for:
1. Accept/decline request transactions where membership and capacity must change atomically.
2. Explicit project start and profile snapshot creation.
3. AI brief generation, validation, locking, and fixed deadline assignment.
4. @Cairn invocation after explicit mention, with project-scoped context.
5. Evidence collection and evaluation orchestration.
6. Verified skill progression and append-only evidence history.

Until these services are deployed and secured, the corresponding UI must show a truthful unavailable/pending state. A local simulation must never be presented as live AI or verified evaluation.

## 8. Domain invariants to encode and test

- One pending join request per applicant/team.
- A user cannot join a full, archived, or otherwise closed team.
- Only the team creator can decide join requests and mark the team ready/start its project.
- Team creation and join-request creation never start a project.
- Project start requires the agreed minimum team readiness and creates at most one active project for that team.
- A locked brief and deadline are immutable except through an audited correction workflow.
- Only project members can read project-private tasks, chat, submissions, and evaluation details.
- @Cairn is invoked only when the message explicitly mentions it.
- A project-level result never implies equal individual contribution.
- Team assessment and every individual assessment are separate records with separate evidence and access controls.
- An individual failure or reliability penalty is scoped only to that member; it must never change another member's assessment.
- Individual attribution must account for agreed task ownership, reassignment history, blockers, dependencies, and opportunity to contribute.
- Verified technical skill changes require sufficient evidence against a skill-specific rubric; one missed task or one failed project is insufficient.
- Individual assessment documents are private to their subject and authorized review roles; team members can see team results and their own assessment only.
- Self-reported skill values never write verified levels.
- Inactivity alone never lowers a verified skill.
- Evaluation/skill changes require traceable evidence, rubric version, rationale, and confidence.

## 9. Error and observability contract

Use typed application failures for at least:
- unauthenticated / session expired
- permission denied
- not found
- invalid lifecycle transition
- team full / duplicate request
- validation failure
- network unavailable / timeout
- backend unavailable
- stale or conflicting update

Show users a clear message and retry path where safe. Log technical diagnostics without logging passwords, tokens, or unnecessary private content. Use idempotency keys for operations that may be retried, especially project generation and evaluation.

## 10. Migration and implementation sequence

### Phase A — Architecture and baseline
- Confirm current branch/head and protect other branches.
- Preserve the tested Firebase Auth configuration.
- Add core test fixtures/build baseline and document known current behavior.
- Implement no feature rewrite until contracts and test strategy are reviewed.

### Phase B — Auth and profile foundation
- Make account state UID-scoped.
- Load/save profile and self-reported tracks/skills through repositories.
- Add sign-out/account-switch isolation tests.
- Verify Firestore rules for owner-only profile writes.

### Phase C — Teams
- Persist teams, members, and join requests.
- Implement creator authorization, capacity, duplicate-request prevention, and atomic acceptance.
- Test two-user behavior with Firebase Emulator Suite before deploying rules/functions.

### Phase D — Project lifecycle and workspace
- Implement readiness and explicit project start.
- Add backend brief-generation contract and validation.
- Persist tasks, milestones, and project-scoped chat.
- Add multi-member and multi-project selection tests.

### Phase E — Submission, evidence, evaluation, Growth
- Implement artifact metadata and consent-aware integrations.
- Add trusted team and individual evaluation.
- Add evidence history, reassessment, and profile progression.
- Do not show verified outcomes until the trusted pipeline produces them.

### Phase F — Product polish and release
- Complete responsive/accessibility review and Android emulator journeys.
- Run unit, widget, integration, rules, and end-to-end regression suites.
- Configure production signing, release configuration, monitoring, and operational limits.
- Revisit deferred modules only after core acceptance criteria pass.

## 11. Required validation gates

Each phase must pass its own gate before the next phase begins:
- Static analysis and formatting.
- Domain unit tests.
- Widget tests for loading/empty/error/success states.
- Firebase Emulator integration tests for reads, writes, and authorization.
- Cross-account isolation tests.
- Android emulator journey tests for the affected flow.
- Self-review for fake data, dead buttons, misleading success states, and inaccessible states.

The final release gate includes the complete core loop from a new account through individual evidence-backed evaluation. A green compile alone is not product acceptance.
