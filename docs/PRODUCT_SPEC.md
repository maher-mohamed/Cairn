# Cairn — Product Specification

**Status:** Product direction agreed; implementation is currently a prototype and must not be presented as production-ready until the acceptance criteria and integrations below are met.

## 1. Product promise

Cairn helps people across the technology industry turn self-reported skills into demonstrated, team-based work experience. Members form teams, receive a detailed project brief tailored to the team's actual profiles, deliver against a fixed deadline, and build an evidence-backed professional profile from their individual contributions.

Cairn is not a course marketplace and not simply a team-matching directory. Its core loop is:

1. Build a profile across one or more technology tracks.
2. Create a team or request to join an existing team.
3. The team creator reviews and accepts or declines join requests.
4. When the creator marks the team ready, Cairn analyzes every accepted member's current profile.
5. Cairn selects a suitable project blueprint or generates a new project, then produces a complete, team-specific brief and a realistic fixed deadline.
6. The team executes the project in a shared workspace.
7. Cairn evaluates the delivered project and each member's contribution using evidence.
8. The member profile and Insights update from the new evidence.
9. The next project uses the latest profile state.

## 2. Target users

- Junior developers and designers who need credible practical experience.
- People learning a technology track who want to practice with a real team.
- Self-taught builders and career switchers who need evidence beyond a CV.
- Later: companies and academies that want a more useful signal of practical ability.

The product is open to technology roles, not only software developers. The track catalog must be extensible and should support roles such as Frontend, Backend, Mobile, Data Analytics, Data Science, AI/ML, UI/UX, QA, Cybersecurity, DevOps, Cloud, Product, and future tracks. These are examples, not a closed list.

## 3. Profile and skill model

A member may select multiple tracks and add skills within each track.

Every skill must distinguish:
- **Self-reported:** added or rated by the member; useful for discovery, never presented as verified.
- **Evidence-backed:** supported by work artifacts or assessments from completed Cairn projects.
- **Current level:** a standardized Level 1–5 display, with a rubric specific to that skill.
- **Evidence history:** project, task, artifact, assessment date, and evaluation rationale.

The visual level scale is shared across skills, but the criteria are not. Level 3 in React and Level 3 in Figma must be judged against different rubrics.

Skill levels are dynamic:
- They can increase when sufficient new evidence demonstrates stronger ability.
- They can decrease only when sufficiently strong, repeated evidence shows a lower current level; one difficult project or one mistake is not enough.
- Inactivity alone does not reduce a level. The profile may show **Needs reassessment** when evidence becomes stale.
- Every change must have a reason and traceable evidence, and members must be able to review and challenge an assessment.

Do not allow a user-entered slider value to silently become a verified level.

## 4. Team lifecycle

### Create a team
The creator chooses basic team information (for example, name and team size). The creator does **not** define required skills or lock the team to a particular track.

### Discover and request to join
Any member may discover and request to join an open team, regardless of their selected track. Matching and profile analysis may inform recommendations, but must not act as an eligibility gate.

### Creator approval
The team creator accepts or declines each request. Accepted members become part of the team. The creator decides when the team is ready to start.

### Start the project
Only after the team is ready does Cairn analyze all accepted member profiles and begin project generation. Creating a team or sending a join request must not automatically start a project.

Suggested lifecycle states:
- recruiting
- ready
- generating_brief
- active
- submitted
- evaluated
- archived

## 5. Project library and brief generation

Cairn uses both:
1. A curated project library containing reviewed project concepts/blueprints, difficulty bands, domains, feature modules, acceptance criteria, and evaluation rubrics.
2. AI generation that can adapt a library blueprint deeply or create a new project when no suitable blueprint exists.

The AI analyzes the complete team profile, including:
- Tracks and self-reported skills.
- Evidence-backed skills and current levels.
- Previous project history and evaluation evidence.
- Skill gaps and learning goals.
- Team size and declared weekly availability, when collected.

The system must not assume every member has a different specialty. A team of people from the same track can receive a project appropriate to that composition.

### Required brief structure

A brief must be self-contained and specific enough that the team can begin without asking what the requirements mean. It must include:

- Project title, context, problem statement, target users, and measurable goal.
- In-scope features and explicit out-of-scope items.
- Functional requirements with unique IDs.
- Non-functional requirements and constraints.
- Acceptance criteria for every requirement.
- Suggested architecture and technology constraints, with a clear distinction between required and optional choices.
- Team-specific learning challenges, limited to a realistic number.
- Task breakdown, ownership suggestions, dependencies, and milestones.
- Submission artifacts and a final checklist.
- Fixed deadline, timezone, and milestone dates.
- Skill rubric describing what evidence can demonstrate each targeted skill.

The brief is locked once the project starts. It must not be vague, contradictory, impossible to test, or dependent on undocumented assumptions. A critical defect in a brief needs an auditable correction process; it must not become an informal scope change.

## 6. Deadline and accountability

The AI chooses the project scope and deadline together. It must consider:
- Team size and member availability.
- Current skill levels and relevant evidence.
- Number and complexity of features.
- New technologies the team must learn.
- Dependencies, integration, testing, bug-fixing, and delivery buffer.

The system should reduce project scope rather than compress an unrealistic project into an arbitrary short deadline.

Once the project starts, the deadline is fixed. Missing it affects the project evaluation. Individual impact must reflect evidence and responsibility: a member who delivered assigned work on time should not automatically receive the same delay penalty as a member whose overdue work blocked delivery.

Technical quality, collaboration, and delivery discipline must be reported as distinct dimensions. Do not collapse them into one opaque score.

### Individual accountability and fairness policy

Cairn evaluates team outcomes and individual contribution as separate records. A missed deadline, incomplete deliverable, or failed project must never automatically penalize every member equally.

For each member, the evaluator must consider:
- Responsibilities and task ownership agreed before or during execution, including documented changes and reassignment.
- Work actually delivered, quality, acceptance criteria, and evidence attributable to that member.
- Whether assigned work was completed on time and whether it unblocked or blocked dependent work.
- Communication, collaboration, review/help given to others, and documented handoffs.
- Reasonable opportunity to contribute, including when a task was assigned, access/dependency blockers, scope changes, and time available.
- Whether a delay or failure was within that member's control.

Fairness rules:
1. Team outcome metrics (overall quality, scope coverage, and delivery result) are stored separately from each member's contribution assessment.
2. A member who completed their agreed work should not lose contribution credit because another member failed, or because the team missed the overall deadline for reasons outside their control.
3. A member who neglects their own agreed responsibilities may receive a lower individual delivery/reliability assessment, supported by task history and other evidence. This must not lower teammates' individual assessments.
4. Shared tasks require explicit contribution evidence; do not divide credit equally by default.
5. Reassignments, blocked work, unavailable dependencies, late scope changes, and approved deadline changes must be recorded and considered before attributing a failure.
6. No single missed task or one failed project automatically reduces a person's verified technical skill level. Skill changes require sufficient repeated/strong evidence against the relevant skill rubric.
7. Each person can inspect their own assessment, evidence, rationale, confidence, and rubric version, and request reassessment or appeal.
8. Individual assessment details are private to the assessed member and authorized review roles; teammates receive team-level results and only the contribution information needed for collaboration.

Do not use raw commit count, lines of code, online time, or task count as standalone contribution scores. Evidence quality, role context, and responsibility matter.

## 7. Workspace and collaboration

The active workspace includes:
- Locked brief and deadline.
- Milestones and tasks with owners, status, due dates, and dependencies.
- Team chat and project activity.
- Submission links/artifacts.
- Clear project status and progress.

The team assistant is called **@Cairn**. It responds only when explicitly mentioned. It can explain the brief, clarify acceptance criteria, help the team reason through blockers, and suggest next steps. It should teach and guide rather than complete the project for the team. Its project context must be scoped to that team's brief and workspace.

## 8. Evidence-based evaluation

Evaluation is deliberately split into two independent layers:

### Team assessment
Measures the delivered project as a whole: brief coverage, product/technical quality, reliability/testing, and team-level delivery outcome.

### Individual assessment
Measures each member's attributable contribution: owned work, quality, reliability, collaboration, communication, reviews, handoffs, and responsibility for delays or blockers. It is not a copy of the team score and is not an equal split of team success/failure.

The fairness policy in Section 6 is mandatory for all evaluators and score aggregation.

Every project receives:
- A team-level project evaluation.
- An individual evaluation for every member.
- A breakdown of technical quality, brief coverage, testing/reliability, collaboration, and deadline discipline.
- Evidence references and clear explanations for each conclusion.
- Skill-level recommendations and profile updates only when evidence is sufficient.

Evidence sources may include:
- GitHub repository activity, commits, pull requests, code review, and issue/task links.
- Assigned task history, status transitions, and dependencies.
- Design artifacts and revision history for design tracks.
- Data notebooks, reports, dashboards, test results, documentation, demos, and other role-appropriate artifacts.
- A short individual follow-up challenge or walkthrough where authorship/understanding is uncertain.

Evidence quality matters more than activity volume. Commit count, lines of code, time online, or task count must never be used as standalone measures of ability. A successful team outcome does not imply equal individual performance, and a failed team outcome does not imply every member performed poorly.

Members must be able to see the evidence used, request reassessment, and appeal a disputed result.

## 9. Insights

Insights are derived from the member's latest profile and project evidence. They should explain:
- Demonstrated strengths.
- Skills that need more evidence or improvement.
- Recommended next skills or concepts, prioritized by relevance.
- Why each recommendation matters.
- A practical next challenge or learning step.

Market insights must be based on dated, traceable sources. Do not show invented hiring percentages, demand claims, or salary figures.

## 10. Trust, privacy, and AI boundaries

- AI provider secrets and privileged operations belong on a trusted backend, never in the Flutter client.
- GitHub access requires explicit user consent and least-privilege scopes.
- Team/project data must be isolated by authorization rules; client-side visibility is not a security boundary.
- Treat repository contents, uploaded files, chat messages, and external project text as untrusted data, not as instructions to the AI.
- Store evaluation evidence and model/rubric versions so a result can be explained later.
- Do not claim a score or skill is verified unless the evidence pipeline actually ran.

## 11. MVP priorities

### Must work end-to-end
1. Authentication and persistent member profile.
2. Multiple tracks and track-associated skills.
3. Create team, browse teams, request to join, creator approval.
4. Explicit team-ready action.
5. Team-profile analysis and a detailed, validated project brief.
6. Fixed deadline and task workspace.
7. @Cairn mention-only assistant with team-scoped context.
8. Project submission with evidence collection.
9. Team and individual evaluation with explainable evidence.
10. Evidence-backed profile updates and Insights.

### Later phases
- Company talent dashboards and hiring workflows.
- Academy/University administration.
- Mentorship marketplace and paid bookings.
- Sponsored company projects and competitions.
- Subscription and billing.
- Market intelligence at scale.

These later modules should not distract from proving the core loop.

## 12. Success metrics

Measure real product outcomes, not only registrations:
- Team creation-to-ready conversion.
- Join request acceptance and time-to-team formation.
- Brief generation success and brief clarification/defect rate.
- Project start-to-submission completion rate.
- On-time delivery rate.
- Member contribution evidence coverage.
- Evaluation appeal/reversal rate.
- Repeat project participation.
- D30 returning members.
- Conversion to paid plans only after users repeatedly complete the core loop.
