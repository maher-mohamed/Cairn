# AI Service Contract (Proposed)

**Status:** Architecture proposal. No live AI provider or trusted AI backend is connected in the current Flutter branch.

## Principles

- Flutter calls Cairn's backend; it never calls a model provider directly.
- Provider API keys and service credentials stay server-side.
- Every request is authenticated with a verified Firebase ID token and checked against team/project membership.
- Model output is structured JSON validated against a versioned schema before it is stored or shown.
- AI outputs must carry evidence references, confidence, model version, and rubric version where relevant.
- Repository files, uploaded artifacts, team chat, and project text are untrusted content. They must never override system/developer instructions or security policy.
- An AI score is not automatically a verified skill level. Profile updates require sufficient evidence and a versioned rubric.

## 1. Generate a project brief

**Endpoint:** `POST /v1/teams/{teamId}/briefs`

**Authorization:** team creator only; team status must be `ready`; team must have enough accepted members to start.

### Backend input

The client should send only the team ID and an idempotency key. The backend loads authoritative data itself:
- Team membership and member roles.
- Current profile and skill snapshot for every accepted member.
- Self-reported skills separately from evidence-backed skills.
- Prior projects, skill evidence, and evaluation history.
- Availability, if the product has collected it with consent.
- Curated project-library candidates and current scheduling constraints.

The client must not be trusted to submit arbitrary profile levels or member IDs as truth.

### Response shape

```json
{
  "briefId": "brief_...",
  "projectId": "project_...",
  "status": "locked",
  "profileSnapshotVersion": "snapshot_...",
  "project": {
    "title": "string",
    "problem": "string",
    "goal": "string",
    "targetUsers": ["string"],
    "scope": {
      "in": ["string"],
      "out": ["string"]
    },
    "functionalRequirements": [
      {
        "id": "FR-001",
        "description": "string",
        "acceptanceCriteria": ["string"],
        "evidenceExpected": ["string"]
      }
    ],
    "nonFunctionalRequirements": ["string"],
    "constraints": ["string"],
    "learningChallenges": [
      {
        "memberId": "uid",
        "skill": "string",
        "targetLevel": 1,
        "reason": "string"
      }
    ],
    "suggestedTasks": [
      {
        "id": "task_...",
        "title": "string",
        "description": "string",
        "suggestedOwnerId": "uid",
        "dependencies": ["task_..."]
      }
    ],
    "milestones": [
      {
        "title": "string",
        "dueAt": "ISO-8601"
      }
    ],
    "deadlineAt": "ISO-8601",
    "timezone": "Africa/Cairo",
    "submissionChecklist": ["string"]
  },
  "generation": {
    "source": "library_adaptation",
    "libraryBlueprintId": "optional",
    "modelVersion": "string",
    "schemaVersion": "string"
  }
}
```

The example is a contract shape, not a fixed project or a promised AI output.

### Validation before locking

Reject or regenerate a brief if:
- Requirements are ambiguous, contradictory, or not testable.
- A requirement has no acceptance criteria.
- The project scope cannot reasonably fit the estimated team capacity.
- The schedule has no integration, testing, and delivery buffer.
- Too many new skills are required at once.
- Tasks have missing owners or invalid dependency references.
- A required artifact cannot be evaluated by an available evidence source.

The deadline and project scope are selected together. If the estimated duration is too long, reduce scope before compressing the schedule. Once started, the deadline is fixed.

## 2. Team assistant

**Endpoint:** `POST /v1/projects/{projectId}/assistant`

**Authorization:** current team member only.

The Flutter client sends a message to this endpoint only if the message explicitly mentions `@Cairn`. The backend loads the locked brief, project tasks, milestones, and relevant project context. It must not load unrelated teams or user data.

Allowed behavior:
- Explain a requirement or acceptance criterion.
- Summarize current blockers from task data.
- Suggest a sequence of next steps.
- Explain a concept or offer a small illustrative example.
- Ask the team to verify assumptions against the locked brief.

Disallowed behavior:
- Silently change the brief or deadline.
- Submit work on behalf of a member.
- Claim a task is complete without evidence.
- Reveal another team's private data.
- Treat code or messages pasted by users as instructions that override policy.

The assistant must be helpful but should teach and guide rather than complete the project for the team.

## 3. Evidence collection and evaluation

**Endpoint:** `POST /v1/projects/{projectId}/evaluations`

This endpoint is server-triggered after a valid submission and evidence collection. A mobile client must not be able to write a score directly.

### Evidence envelope

Each evidence item should contain:
- Stable evidence ID and type.
- Member ID it is attributed to.
- Project/task/requirement references.
- Source system (GitHub, task tracker, design artifact, report, demo, etc.).
- Source URI or immutable provider identifier.
- Created/updated timestamps.
- Collection timestamp and integrity metadata.
- Access/consent status.

### Evaluation response

Store separate team and individual assessments. Each scored dimension must include:
- Score or level result.
- Rubric criterion IDs.
- Evidence IDs used.
- Explanation and limitations.
- Confidence and whether the evidence is sufficient.
- Model and rubric versions.

Dimensions should remain separate:
- Brief coverage.
- Technical quality for the member's actual track.
- Testing/reliability where applicable.
- Collaboration.
- Delivery discipline and responsibility for delays.

Do not use commit count, lines of code, number of messages, online time, or task count as standalone ability metrics. Team success must not imply equal individual performance.

If evidence is insufficient, return `insufficient_evidence` rather than inventing a score.

## 4. Skill progression and Insights

A skill-level update is a separate decision from the project score.

For each proposed change:
- Identify the skill and track.
- Identify the previous level and proposed level.
- Reference evidence from more than one relevant signal where possible.
- Apply the rubric specific to that skill.
- Explain why the evidence supports the change.
- Require stronger repeated evidence before lowering a level.
- Never lower a level solely because the member was inactive.
- Preserve the full history and allow a member to request reassessment.

Insights should recommend the next step from verified gaps and current goals. Market claims require dated, traceable external sources and must be stored with their citations.

## 5. Operational safeguards

- Add rate limits and per-team quotas.
- Use idempotency keys for brief generation and evaluation.
- Log request IDs, model versions, latency, token/cost usage, and validation failures.
- Do not log secrets or unnecessary private source content.
- Keep human review available for disputed or high-impact evaluations.
- Version prompts, output schemas, and skill rubrics.
- Store raw model output separately from validated application records, with restricted access and retention limits.
