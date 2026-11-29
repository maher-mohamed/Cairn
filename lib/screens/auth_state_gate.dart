import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/cairn_shell_screen.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';
import '../services/firebase_profile_service.dart';

/// Restores an existing Firebase session before showing the signed-out flow.
class AuthStateGate extends StatefulWidget {
  const AuthStateGate({
    super.key,
    required this.signedOutChild,
  });

  final Widget signedOutChild;

  @override
  State<AuthStateGate> createState() => _AuthStateGateState();
}

class _AuthStateGateState extends State<AuthStateGate> {
  StreamSubscription<User?>? _subscription;
  User? _user;
  bool _isChecking = true;
  String? _activeUid;
  int _authEventGeneration = 0;
  late final bool _firebaseAvailable = Firebase.apps.isNotEmpty;

  @override
  void initState() {
    super.initState();

    if (!_firebaseAvailable) {
      _isChecking = false;
      return;
    }

    _subscription = FirebaseAuth.instance.authStateChanges().listen(
      _handleAuthState,
      onError: (_) {
        if (!mounted) return;
        _authEventGeneration++;
        _activeUid = null;
        CairnStateScope.read(context).resetForSignedOut();
        setState(() {
          _user = null;
          _isChecking = false;
        });
      },
    );
  }

  Future<void> _handleAuthState(User? user) async {
    if (!mounted) return;

    final eventGeneration = ++_authEventGeneration;
    final appState = CairnStateScope.read(context);

    if (user == null) {
      _activeUid = null;
      appState.resetForSignedOut();
      if (!mounted || eventGeneration != _authEventGeneration) return;
      setState(() {
        _user = null;
        _isChecking = false;
      });
      return;
    }

    if (_activeUid != user.uid) {
      appState.resetForSignedOut();
      _activeUid = user.uid;
    }

    await FirebaseProfileService.loadInto(
      appState,
      user,
      isCurrent: () =>
          mounted &&
          eventGeneration == _authEventGeneration &&
          FirebaseAuth.instance.currentUser?.uid == user.uid,
    );

    if (!mounted || eventGeneration != _authEventGeneration) return;
    setState(() {
      _user = user;
      _isChecking = false;
    });
  }

  @override
  void dispose() {
    _authEventGeneration++;
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_firebaseAvailable) {
      return widget.signedOutChild;
    }

    if (_isChecking) {
      return const Scaffold(
        backgroundColor: CairnColors.background,
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_user == null) {
      return widget.signedOutChild;
    }

    return const CairnShellScreen();
  }
}
