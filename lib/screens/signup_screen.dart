import 'package:material_ui/material_ui.dart';

import '../navigation/cairn_routes.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_buttons.dart';
import '../widgets/cairn_inputs.dart';

/// Screen 02: Create your account.
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameCtrl = TextEditingController(text: 'Youssef Adel');
  final _emailCtrl = TextEditingController(text: 'youssef@example.com');
  final _passwordCtrl = TextEditingController(text: 'cairn2026demo');
  bool _agreed = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    CairnStateScope.read(context).updateProfile(
      name: _nameCtrl.text,
      email: _emailCtrl.text,
    );
    Navigator.of(context).pushNamedAndRemoveUntil(
      CairnRoutes.interests,
      (route) => route.isFirst,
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
                      'Create your account',
                      style: CairnTypography.displayMedium(),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Join a team that needs your skill, or start your own.',
                      style: CairnTypography.bodyLarge(
                        color: CairnColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    CairnTextField(
                      label: 'Full name',
                      controller: _nameCtrl,
                    ),
                    const SizedBox(height: 16),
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
                      helperText: 'At least 8 characters, one number.',
                    ),
                    const SizedBox(height: 18),
                    CairnCheckboxRow(
                      value: _agreed,
                      onChanged: (v) => setState(() => _agreed = v),
                      label:
                          'I agree to the Terms and Privacy Policy, and I understand a project brief cannot be changed once locked.',
                    ),
                    const SizedBox(height: 22),
                    CairnPrimaryButton(
                      label: 'Create account',
                      onPressed: _agreed ? _submit : null,
                    ),
                    const SizedBox(height: 20),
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
                            onTap: _submit,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CairnOAuthTile(
                            icon: Icons.mail_outline_rounded,
                            label: 'Google',
                            onTap: _submit,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Already a member? ',
                            style: CairnTypography.body(
                              color: CairnColors.textSecondary,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(context)
                                .pushReplacementNamed(CairnRoutes.signin),
                            child: Text(
                              'Sign in',
                              style: CairnTypography.subtitle(
                                color: CairnColors.primary,
                              ).copyWith(fontSize: 14.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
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
