import 'package:material_ui/material_ui.dart';

import '../navigation/cairn_routes.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_bottom_nav.dart';
import '../widgets/cairn_buttons.dart';
import '../widgets/cairn_cards.dart';
import '../widgets/cairn_logo.dart';

/// Screen 16: Topic-aware AI study help with dynamic explanations, code snippets & quiz.
class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key, this.topic});

  final String? topic;

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  int _step = 1;
  int? _selectedAnswer;

  ({
    List<String> steps,
    String fileName,
    String codeSnippet,
    String question,
    String optionA,
    String optionB,
  }) _contentForTopic(String subject) {
    final lower = subject.toLowerCase();
    if (lower.contains('test') || lower.contains('pytest')) {
      return (
        steps: const [
          'Automated tests verify your endpoints work before teammates or clients pull your code.',
          'Think of each test as a tiny robot user: it calls a function with sample input and checks the output.',
          'Keep test files under a `tests/` folder starting with `test_` so pytest discovers them automatically.',
          'Run `pytest -v` in CI before every merge so broken commits never reach production.',
        ],
        fileName: 'tests/test_import.py',
        codeSnippet: 'def test_csv_import_counts_rows():\n'
            '    rows = parse_sales("sample.csv")\n'
            '    assert len(rows) == 3\n'
            '    assert rows[0]["qty"] > 0',
        question: 'How does pytest discover test functions automatically?',
        optionA: 'Functions prefixed with test_',
        optionB: 'Any file named helper.py',
      );
    }
    if (lower.contains('rest') ||
        lower.contains('api') ||
        lower.contains('fastapi')) {
      return (
        steps: const [
          'A REST API exposes resources like `/sales` and `/stock` over HTTP methods (GET, POST, PATCH).',
          'Think of HTTP methods as verbs: GET reads data, POST creates records, PATCH updates fields.',
          'Always return clear status codes (200 OK, 201 Created, 422 Validation Error) and typed JSON.',
          'Use Pydantic schemas in FastAPI so invalid payloads fail fast with helpful error messages.',
        ],
        fileName: 'routes/sales.py',
        codeSnippet: '@app.post("/sales/import", status_code=201)\n'
            'def import_sales(payload: SalesBatch):\n'
            '    saved = repo.save_batch(payload.items)\n'
            '    return {"imported": len(saved)}',
        question: 'Which HTTP status code fits creating a new resource?',
        optionA: '201 Created',
        optionB: '404 Not Found',
      );
    }
    if (lower.contains('flutter') || lower.contains('dart')) {
      return (
        steps: const [
          'Flutter builds cross-platform UI from a single reactive widget tree.',
          'Keep widgets small and pull shared app state into a ChangeNotifier so screens stay in sync.',
          'Use `ListView.builder` for long lists and `SafeArea` to protect content from system bars.',
          'Run `flutter test` after changes to catch layout overflows early.',
        ],
        fileName: 'lib/widgets/task_tile.dart',
        codeSnippet: 'class TaskTile extends StatelessWidget {\n'
            '  const TaskTile({super.key, required this.title});\n'
            '  final String title;\n'
            '  @override\n'
            '  Widget build(BuildContext context) => Text(title);\n'
            '}',
        question: 'What keeps a long scrollable list fast in Flutter?',
        optionA: 'ListView.builder',
        optionB: 'Nested Columns without scrolling',
      );
    }
    // Default / Docker
    return (
      steps: [
        '$subject packages your app with its dependencies into an image. Containers started from that image run the same on your laptop, a teammate\'s machine and a server.',
        'Think of an image as a frozen recipe of your app, and a container as the running kitchen made from that recipe.',
        'Each line in the Dockerfile layers Python, your source files, pip packages, and the command that starts your server.',
        'Run `docker build -t app .` and `docker run -p 8000:8000 app` for one-command deploy.',
      ],
      fileName: 'Dockerfile',
      codeSnippet: 'FROM python:3.12-slim\n'
          'COPY . /app\n'
          'RUN pip install -r /app/requirements.txt\n'
          'CMD ["python", "/app/main.py"]',
      question: 'What does a container start from?',
      optionA: 'An image',
      optionB: 'A git branch',
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final subject = widget.topic ?? 'Docker';
    final lesson = _contentForTopic(subject);

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'AI study help',
              showBack: true,
              hasUnreadNotifications: state.hasUnreadNotifications,
              onBellTap: () =>
                  Navigator.of(context).pushNamed(CairnRoutes.notifications),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  CairnSpacing.screenHorizontal,
                  8,
                  CairnSpacing.screenHorizontal,
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          const CairnBadge(
                            label: 'Personalized lesson',
                            tone: CairnBadgeTone.blue,
                          ),
                          Text(
                            'Linked to ${state.activeProjectTitle}',
                            style: CairnTypography.body(
                              color: CairnColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '$subject, explained for your project',
                      style: CairnTypography.displayMedium(),
                    ),
                    const SizedBox(height: 16),
                    CairnCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const CairnSparkleIcon(size: 16),
                              const SizedBox(width: 8),
                              Text(
                                'Cairn AI tutor',
                                style: CairnTypography.subtitle(
                                  color: CairnColors.primary,
                                ).copyWith(fontSize: 14.5),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            lesson.steps[_step - 1],
                            style: CairnTypography.bodyLarge(
                              color: CairnColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: CairnColors.surfaceCode,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: CairnColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  child: Text(
                                    lesson.fileName,
                                    style: CairnTypography.body(
                                      color: CairnColors.textSecondary,
                                    ),
                                  ),
                                ),
                                const Divider(
                                  height: 1,
                                  color: CairnColors.borderSubtle,
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Text(
                                    lesson.codeSnippet,
                                    style: CairnTypography.mono(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                CairnOutlinePillButton(
                                  label: 'Simpler please',
                                  onPressed: () => setState(() {
                                    _step = (_step % 4) + 1;
                                  }),
                                ),
                                Text(
                                  'Step $_step of 4',
                                  style: CairnTypography.body(
                                    color: CairnColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    const CairnSectionHeader(title: 'QUICK CHECK'),
                    const SizedBox(height: 12),
                    CairnCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lesson.question,
                            style: CairnTypography.subtitle(),
                          ),
                          const SizedBox(height: 14),
                          _QuizOption(
                            label: lesson.optionA,
                            selected: _selectedAnswer == 0,
                            isCorrect: true,
                            onTap: () {
                              setState(() => _selectedAnswer = 0);
                            },
                          ),
                          const SizedBox(height: 10),
                          _QuizOption(
                            label: lesson.optionB,
                            selected: _selectedAnswer == 1,
                            isCorrect: false,
                            onTap: () => setState(() => _selectedAnswer = 1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    CairnSoftButton(
                      label: 'Back to building',
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CairnBottomNav(
        currentTab: CairnTab.learn,
        onSelectTab: (tab) => Navigator.of(context).pushNamedAndRemoveUntil(
          CairnRoutes.shell,
          (r) => false,
          arguments: tab,
        ),
      ),
    );
  }
}

class _QuizOption extends StatelessWidget {
  const _QuizOption({
    required this.label,
    required this.selected,
    required this.isCorrect,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool isCorrect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = !selected
        ? CairnColors.border
        : (isCorrect ? CairnColors.primary : CairnColors.redBadgeText);
    final bgColor = !selected
        ? CairnColors.surfaceElevated.withValues(alpha: 0.45)
        : (isCorrect ? CairnColors.emeraldTintBg : CairnColors.redBadgeBg);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(label, style: CairnTypography.bodyLarge()),
            ),
            if (selected)
              Icon(
                isCorrect ? Icons.check_circle_outline : Icons.close_rounded,
                size: 18,
                color: isCorrect
                    ? CairnColors.primary
                    : CairnColors.redBadgeText,
              ),
          ],
        ),
      ),
    );
  }
}
