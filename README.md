# Cairn

**Cairn helps people in tech turn skills into demonstrated team experience.**

Members create or join teams, work through a project brief tailored to the team's current abilities, deliver against a fixed deadline, and build a profile backed by evidence from real project contributions.

> **Project status:** prototype / MVP in progress. The committed repository currently contains demo-driven Flutter screens and deterministic domain placeholders. Do not treat the current demo scores, market metrics, authentication flows, or project generation as production services.

## Product loop

1. Create a profile with one or more technology tracks and self-reported skills.
2. Create a team or request to join any open team.
3. The team creator approves members and decides when the team is ready.
4. Cairn analyzes all accepted member profiles.
5. Cairn selects and adapts a curated project blueprint or generates a new project brief.
6. The brief includes detailed requirements, acceptance criteria, tasks, milestones, learning challenges, and a realistic fixed deadline.
7. The team executes and submits its work.
8. Cairn evaluates the team and each member from evidence.
9. Verified evidence updates skill levels and personalized Insights.

Read the [Product Specification](docs/PRODUCT_SPEC.md), [Repository Audit](docs/TECHNICAL_AUDIT.md), [AI Service Contract](docs/AI_SERVICE_CONTRACT.md), and [Firestore Data Model](docs/FIRESTORE_DATA_MODEL.md) for the product rules, known gaps, and proposed backend architecture.

## Technology

- Flutter / Dart
- Material UI components
- Firebase integration is being synchronized from a locally tested setup; it is not yet present in this committed branch.
- Future AI provider calls must be made through a trusted backend. Never put provider secrets in the Flutter client.

## Repository structure

```
lib/
  data/        Demo data and current view models
  domain/      Pure domain helpers (prototype implementations)
  models/      App models
  navigation/  Named routes
  screens/     Flutter screens
  state/       Current in-memory application state
  theme/       Cairn design tokens and theme
  widgets/     Reusable UI components
test/
  domain/      Domain unit tests
  widget_test.dart
docs/
  PRODUCT_SPEC.md
  TECHNICAL_AUDIT.md
  AI_SERVICE_CONTRACT.md
  FIRESTORE_DATA_MODEL.md
```

## Run locally

Requirements:
- Flutter SDK compatible with the Dart constraint in `pubspec.yaml`.
- Android Studio or VS Code with Flutter tooling.

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Quality gate

A GitHub Actions workflow is configured to run static analysis and tests on pushes and pull requests. Its first run has not yet been verified; a green CI run is required before merging changes.

## Security and licensing

- Cairn is proprietary. See [LICENSE](LICENSE).
- Do not commit private signing keys, service-account credentials, API secrets, or local environment files.
- Firebase client configuration is not a substitute for correct Firestore Security Rules.
- Evaluation results must not be described as verified unless the relevant evidence pipeline has actually run.
