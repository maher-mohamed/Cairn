import 'package:material_ui/material_ui.dart';

import '../navigation/cairn_routes.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_buttons.dart';
import '../widgets/cairn_logo.dart';

/// Screen 01 (`01-welcome.png`): Brand welcome & value proposition.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CairnSpacing.screenHorizontal,
            vertical: CairnSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(flex: 2),
              Center(
                child: Column(
                  children: [
                    const CairnLogo(size: 74),
                    const SizedBox(height: 12),
                    Text(
                      'Cairn',
                      style: CairnTypography.brandTitle(size: 32),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              Text(
                'Build with a team that\nneeds you.',
                style: CairnTypography.displayLarge(),
              ),
              const SizedBox(height: 14),
              Text(
                'Find a team missing your skill, or start one. Cairn AI writes the project brief. You ship it as written.',
                style: CairnTypography.bodyLarge(color: CairnColors.textSecondary),
              ),
              const SizedBox(height: 28),
              const _FeatureBullet(
                icon: Icons.people_outline_rounded,
                text: 'Teams built around skills, not random chats',
              ),
              const SizedBox(height: 16),
              const _FeatureBullet(
                icon: Icons.lock_outline_rounded,
                text: 'One binding brief, a fixed deadline',
              ),
              const SizedBox(height: 16),
              const _FeatureBullet(
                customIcon: CairnSparkleIcon(size: 20),
                text: 'AI review, a skill profile companies can trust',
              ),
              const Spacer(flex: 3),
              CairnPrimaryButton(
                label: 'Create account',
                onPressed: () =>
                    Navigator.of(context).pushNamed(CairnRoutes.signup),
              ),
              const SizedBox(height: 12),
              CairnSecondaryButton(
                label: 'I already have an account',
                onPressed: () =>
                    Navigator.of(context).pushNamed(CairnRoutes.signin),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureBullet extends StatelessWidget {
  const _FeatureBullet({
    this.icon,
    this.customIcon,
    required this.text,
  });

  final IconData? icon;
  final Widget? customIcon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        customIcon ??
            Icon(
              icon,
              size: 20,
              color: CairnColors.primary,
            ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: CairnTypography.bodyLarge(color: CairnColors.textPrimary),
          ),
        ),
      ],
    );
  }
}
