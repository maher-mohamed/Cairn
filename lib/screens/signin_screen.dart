import 'package:material_ui/material_ui.dart';

import '../navigation/cairn_routes.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_buttons.dart';
import '../widgets/cairn_inputs.dart';

/// Screen 03: Welcome back / Sign in.
class SigninScreen extends StatefulWidget {
  const SigninScreen({super.key});

  @override
  State<SigninScreen> createState() => _SigninScreenState();
}

class _SigninScreenState extends State<SigninScreen> {
  final _emailCtrl = TextEditingController(text: 'youssef@example.com');
  final _passwordCtrl = TextEditingController(text: 'cairn2026demo');

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _signIn() {
    CairnStateScope.read(context).updateProfile(email: _emailCtrl.text);
    Navigator.of(context).pushNamedAndRemoveUntil(
      CairnRoutes.shell,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const CairnTopBar.brand(
              showBack: true,
              centerBrand: true,
              showBell: false,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: CairnSpacing.screenHorizontal,
                  vertical: CairnSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back',
                      style: CairnTypography.displayMedium(),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your team and your deadline are waiting.',
                      style: CairnTypography.bodyLarge(
                        color: CairnColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 22),
                    CairnTextField(
                      label: 'Email',
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    CairnTextField(
                      label: 'Password',
                      controller: _passwordCtrl,
                      obscureText: true,
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Password reset link sent to ${_emailCtrl.text}',
                              ),
                            ),
                          );
                        },
                        child: Text(
                          'Forgot password?',
                          style: CairnTypography.subtitle(
                            color: CairnColors.primary,
                          ).copyWith(fontSize: 14.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    CairnPrimaryButton(
                      label: 'Sign in',
                      onPressed: _signIn,
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        const Expanded(
                          child: Divider(color: CairnColors.borderSubtle),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'or continue with',
                            style: CairnTypography.label(
                              color: CairnColors.textSecondary,
                            ),
                          ),
                        ),
                        const Expanded(
                          child: Divider(color: CairnColors.borderSubtle),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: CairnOAuthTile(
                            icon: Icons.code_rounded,
                            label: 'GitHub',
                            onTap: _signIn,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CairnOAuthTile(
                            icon: Icons.mail_outline_rounded,
                            label: 'Google',
                            onTap: _signIn,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Center(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'New to Cairn? ',
                            style: CairnTypography.body(
                              color: CairnColors.textSecondary,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(context)
                                .pushReplacementNamed(CairnRoutes.signup),
                            child: Text(
                              'Create an account',
                              style: CairnTypography.subtitle(
                                color: CairnColors.primary,
                              ).copyWith(fontSize: 14.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
