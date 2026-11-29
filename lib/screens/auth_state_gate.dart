import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/cairn_shell_screen.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';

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
        setState(() {
          _user = null;
          _isChecking = false;
        });
      },
    );
  }

  Future<void> _handleAuthState(User? user) async {
    if (!mounted) return;

    if (user == null) {
      setState(() {
        _user = null;
        _isChecking = false;
      });
      return;
    }

    final appState = CairnStateScope.read(context);
    appState.updateProfile(
      name: user.displayName,
      email: user.email,
    );

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 5));
      final profile = snapshot.data();

      if (profile != null) {
        final savedName = profile['name'];
        appState.updateProfile(
          name: savedName is String ? savedName : user.displayName,
          email: profile['email'] is String
              ? profile['email'] as String
              : user.email,
        );

        final interests = profile['interests'];
        if (interests is List) {
          for (final interest in interests) {
            if (interest is String &&
                !appState.selectedTracks.contains(interest)) {
              appState.toggleTrack(interest);
            }
          }
        }

        final skills = profile['skills'];
        if (skills is List) {
          for (final item in skills) {
            if (item is Map) {
              final name = item['name'];
              final level = item['level'];
              final track = item['track'];
              if (name is String && level is num) {
                appState.setSkillLevel(
                  name,
                  level.toInt(),
                  track: track is String ? track : null,
                );
              }
            }
          }
        }
      }
    } catch (_) {
      // Keep sign-in available when the profile read is temporarily offline.
    }

    if (!mounted) return;
    setState(() {
      _user = user;
      _isChecking = false;
    });
  }

  @override
  void dispose() {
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
