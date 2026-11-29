
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _agreed = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String? _validateInputs() {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (name.isEmpty) {
      return 'Please enter your full name.';
    }

    if (email.isEmpty ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Please enter a valid email address.';
    }

    if (password.length < 8) {
      return 'Password must be at least 8 characters.';
    }

    if (!RegExp(r'\d').hasMatch(password)) {
      return 'Password must contain at least one number.';
    }

    if (!_agreed) {
      return 'Please agree to the Terms and Privacy Policy.';
    }

    return null;
  }

  Future<void> _submit() async {
    if (_isLoading) return;

    final validationError = _validateInputs();

    if (validationError != null) {
      _showMessage(validationError);
      return;
    }

    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;

    setState(() => _isLoading = true);

    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;

      if (user == null) {
        throw Exception('Account creation returned no user.');
      }

      await user.updateDisplayName(name);

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'uid': user.uid,
        'name': name,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'interests': [],
        'skills': [],
        'photoUrl': null,
      });

      if (!mounted) return;

      CairnStateScope.read(context).updateProfile(
        name: name,
        email: email,
      );

      Navigator.of(context).pushNamedAndRemoveUntil(
        CairnRoutes.interests,
        (route) => route.isFirst,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message;

      switch (e.code) {
        case 'email-already-in-use':
          message = 'This email is already registered.';
          break;
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;
        case 'weak-password':
          message = 'Please choose a stronger password.';
          break;
        case 'operation-not-allowed':
          message = 'Email registration is not enabled.';
          break;
        case 'network-request-failed':
          message = 'Network error. Please check your connection.';
          break;
        default:
          message = e.message ?? 'Something went wrong. Please try again.';
      }

      _showMessage(message);
    } on FirebaseException {
      try {
        if (FirebaseAuth.instance.currentUser != null) {
          await FirebaseAuth.instance.signOut();
        }
      } catch (_) {
        // The next sign-in can retry creating the missing profile document.
      }

      if (!mounted) return;
      _showMessage(
        'Your account was created, but profile setup failed. Please sign in again to retry.',
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showOAuthMessage(String provider) {
    _showMessage('$provider sign-in is not configured yet.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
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
                      onChanged: (value) {
                        setState(() => _agreed = value);
                      },
                      label:
                          'I agree to the Terms and Privacy Policy, and I understand a project brief cannot be changed once locked.',
                    ),
                    const SizedBox(height: 22),
                    CairnPrimaryButton(
                      label: _isLoading
                          ? 'Creating account...'
                          : 'Create account',
                      onPressed: (_agreed && !_isLoading) ? _submit : null,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Expanded(
                          child: Divider(
                            color: CairnColors.borderSubtle,
                          ),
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
                          child: Divider(
                            color: CairnColors.borderSubtle,
                          ),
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
                            onTap: () => _showOAuthMessage('GitHub'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CairnOAuthTile(
                            icon: Icons.mail_outline_rounded,
                            label: 'Google',
                            onTap: () => _showOAuthMessage('Google'),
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
                            onTap: _isLoading
                                ? null
                                : () {
                                    Navigator.of(context)
                                        .pushReplacementNamed(
                                      CairnRoutes.signin,
                                    );
                                  },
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
