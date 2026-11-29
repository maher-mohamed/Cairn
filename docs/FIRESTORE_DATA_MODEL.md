# Firestore Data Model (Proposed)

**Status:** Proposed schema for the next backend phase. It is not deployed by this branch. The currently committed app still uses in-memory demo state; the locally tested Firebase work must first be synchronized to GitHub.

## Design rules

- Firebase Authentication UID is the canonical user identifier.
- Keep public profile fields separate from private account data.
- A team has one creator and an explicit lifecycle state.
- Membership is represented by authoritative membership documents, not a client-maintained array alone.
- Join requests are separate documents and accepted atomically with membership creation.
- Projects and briefs are immutable snapshots once locked, except for audited critical-defect corrections.
- Evaluations and skill evidence are written only by trusted backend services.
- Firestore rules enforce access; hiding a button in Flutter is not authorization.

## Collections

### `users/{uid}`

Profile and account-facing fields:
- `uid`, `name`, `email`, `photoUrl`
- `headline`, `bio`, `location` (only if voluntarily supplied)
- `selectedTracks: string[]`
- `createdAt`, `updatedAt`
- `profileVisibility`

Do not store a single mutable skill score as if it were verified. Keep skills and evidence separately.

### `users/{uid}/skills/{skillId}`

- `name`
- `trackId`
- `selfReportedLevel`
- `currentVerifiedLevel` (server-managed; nullable until evidence exists)
- `verificationStatus` (`self_reported`, `verified`, `needs_reassessment`)
- `lastAssessedAt`
- `updatedAt`

### `users/{uid}/skillEvidence/{evidenceId}`

Append-only evidence history:
- `skillId`, `trackId`, `projectId`
- `evidenceType`, `source`, `sourceRef`
- `rubricVersion`, `assessmentId`
- `levelBefore`, `levelAfter`, `reason`
- `createdAt`

Client users may read their own evidence but must not create or alter verified evidence records.

### `teams/{teamId}`

- `name`
- `creatorId`
- `status`: `recruiting`, `ready`, `generating_brief`, `active`, `archived`
- `maxMembers`, `memberCount`
- `createdAt`, `updatedAt`
- `currentProjectId` (nullable)

Do not store required skills selected by the creator. Track/profile fit may be calculated as a recommendation, never as a membership gate.

### `teams/{teamId}/members/{uid}`

- `uid`
- `role`: `creator` or `member`
- `joinedAt`
- `memberStatus`

### `teams/{teamId}/joinRequests/{requestId}`

- `applicantId`
- `status`: `pending`, `accepted`, `declined`, `withdrawn`
- `message` (optional)
- `createdAt`, `updatedAt`
- `decisionBy`, `decisionAt`

Enforce one pending request per applicant/team. Accepting a request must atomically check team capacity, create membership, update member count, and update request status.

### `projects/{projectId}`

- `teamId`
- `briefId`
- `status`: `generating`, `active`, `submitted`, `evaluating`, `evaluated`, `archived`
- `startedAt`, `deadlineAt`, `submittedAt`
- `timezone`
- `profileSnapshotVersion`
- `createdAt`, `updatedAt`

### `projects/{projectId}/briefVersions/{briefId}`

Immutable brief snapshot:
- Problem, goal, target users.
- In-scope and out-of-scope items.
- Functional/non-functional requirements and acceptance criteria.
- Constraints and expected artifacts.
- Learning challenges.
- Suggested tasks and milestones.
- Deadline and timezone.
- Project-library source, model version, schema version.
- Lock timestamp and any audited correction metadata.

### `projects/{projectId}/tasks/{taskId}`

- `title`, `description`
- `ownerId`
- `status`
- `dueAt`
- `dependencyIds`
- `requirementIds`
- `createdAt`, `updatedAt`, `completedAt`
- `assignmentHistory` (append-only events or subcollection): assignee changes, due-date changes, blockers, dependency state, and actor/timestamp/reason

### `projects/{projectId}/taskEvents/{eventId}`

Append-only responsibility evidence:
- `taskId`, `actorId`, `memberId`
- `eventType` (assigned, reassigned, started, blocked, unblocked, status_changed, completed, due_date_changed, accepted)
- `fromValue`, `toValue`, `reason`
- `createdAt`

These events provide context for fair individual attribution. Do not infer neglect solely from a stale task status.

### `projects/{projectId}/messages/{messageId}`

- `senderId`
- `body`
- `createdAt`
- `assistantInvocation` (only true when explicitly mentioning @Cairn)
- `replyToMessageId` (optional)

### `projects/{projectId}/artifacts/{artifactId}`

- `memberId`
- `taskId` and/or `requirementId`
- `type`
- `sourceProvider`
- `sourceRef`
- `capturedAt`
- `metadata`

### `projects/{projectId}/submissions/{submissionId}`

- `submittedBy`
- `repositoryUrl`
- `demoUrl`
- `artifactIds`
- `submittedAt`
- `deadlineStatus`

### `projects/{projectId}/evaluations/{evaluationId}`

Server-managed evaluation:
- `teamAssessment`
- `individualAssessmentCount`
- `evidenceIds`
- `rubricVersion`
- `modelVersion`
- `confidence`
- `status`
- `createdAt`

Store each person's result in a separate document:
`projects/{projectId}/evaluations/{evaluationId}/individualAssessments/{uid}`

Each individual assessment includes:
- `memberId`
- `overallContribution` and dimension-level results (delivery/reliability, work quality, collaboration, communication/reviews)
- `responsibilitySnapshot` (assigned work, ownership changes, due dates, blockers, and dependencies considered)
- `evidenceIds`
- `rationaleByDimension`
- `confidence`, `rubricVersion`, `modelVersion`
- `appealStatus`, `createdAt`

Individual assessment documents are readable by the assessed user and authorized review roles only. Other team members must not read a peer's private assessment. Team members may read the team assessment.

Append per-user contribution history at `users/{uid}/contributionHistory/{recordId}`, containing project/team references, assessment reference, dimension summaries, and timestamp. The backend alone writes this derived history. Do not collapse it into an opaque lifetime score.

Clients must not write or modify evaluation results.

## Access-control outline

| Resource | Read | Create/update |
|---|---|---|
| User profile | Owner; public fields only for permitted profile visibility | Owner for editable fields |
| User skill self-report | Owner | Owner |
| Verified skill/evidence | Owner; limited public summary if visible | Trusted backend only |
| Team listing | Authenticated users for open teams | Creator creates; backend controls lifecycle |
| Team member records | Team members; limited public roster | Trusted backend on approval |
| Join request | Applicant and team creator | Applicant creates/withdraws; creator decides; backend validates capacity |
| Brief/project/task | Team members | Creator/member within role and state rules |
| Chat messages | Team members | Team members; assistant service writes its own replies |
| Submission | Team members | Authorized team member before/after deadline per policy |
| Team evaluation | Team members | Trusted backend only |
| Individual assessment | Assessed user and authorized review roles only | Trusted backend only |
| Contribution history | Owner; authorized review roles | Trusted backend only |

## Required transaction boundaries

1. **Accept join request:** verify creator identity, pending status, no duplicate membership, and capacity; atomically create member record and update team/request state.
2. **Start project:** verify creator, team readiness, minimum member count, and no existing active project; create project-generation job and snapshot member profile versions.
3. **Lock brief:** store immutable brief version, deadline, and requirements; transition team/project state atomically.
4. **Submit project:** enforce one authoritative submission state and record server timestamp for deadline evaluation.
5. **Apply evaluation:** verify evaluation job/version, write team result and separately authorized individual assessments, append skill-evidence and contribution-history events, then update current verified skill summaries. A member's missed work must never modify another member's individual record.

## Migration notes

- Do not overwrite the existing `users/{uid}` profile documents or the already-tested Auth setup.
- Migrate the current `interests` and `skills` arrays into structured track/skill records only after a backup and migration test.
- Deploy rules in a staging Firebase project first.
- Add emulator tests for every rule and transaction before production rollout.
