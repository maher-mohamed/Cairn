import 'package:material_ui/material_ui.dart';

import '../navigation/cairn_routes.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_buttons.dart';
import '../widgets/cairn_logo.dart';

/// Screen 25 (`25-signedout.png`): Signed out confirmation.
class SignedOutScreen extends StatelessWidget {
  const SignedOutScreen({super.key});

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
            children: [
              const Spacer(flex: 2),
              const CairnLogo(size: 76, showGlow: true),
              const SizedBox(height: 36),
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: CairnColors.emeraldTintBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 24,
                  color: CairnColors.primary,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'You are signed out',
                textAlign: TextAlign.center,
                style: CairnTypography.displayMedium(),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'Your team, brief and deadline are saved. The clock keeps running, so sign back in soon.',
                  textAlign: TextAlign.center,
                  style: CairnTypography.bodyLarge(
                    color: CairnColors.textSecondary,
                  ),
                ),
              ),
              const Spacer(flex: 3),
              CairnPrimaryButton(
                label: 'Sign in again',
                onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                  CairnRoutes.signin,
                  (r) => false,
                ),
              ),
              const SizedBox(height: 12),
              CairnSecondaryButton(
                label: 'Back to start',
                onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                  CairnRoutes.welcome,
                  (r) => false,
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
