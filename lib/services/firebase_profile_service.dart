import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../state/cairn_app_state.dart';

/// Reads and writes the signed-in user's profile document.
class FirebaseProfileService {
  FirebaseProfileService._();

  /// Loads profile data only while [isCurrent] confirms this is still the
  /// active authentication event. No state is mutated before the async read
  /// completes, preventing an older account request from overwriting a newer
  /// session.
  static Future<void> loadInto(
    CairnAppState state,
    User user, {
    bool Function()? isCurrent,
  }) async {
    bool sessionIsCurrent() => isCurrent?.call() ?? true;

    try {
      final userRef =
          FirebaseFirestore.instance.collection('users').doc(user.uid);
      final snapshot =
          await userRef.get().timeout(const Duration(seconds: 5));

      if (!sessionIsCurrent()) return;

      if (!snapshot.exists) {
        await userRef.set(
          {
            'uid': user.uid,
            'name': user.displayName ?? '',
            'email': user.email ?? '',
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
            'interests': [],
            'skills': [],
            'photoUrl': user.photoURL,
          },
          SetOptions(merge: true),
        );

        if (!sessionIsCurrent()) return;
        state.updateProfile(name: user.displayName, email: user.email);
        return;
      }

      final profile = snapshot.data();
      if (!sessionIsCurrent()) return;

      state.updateProfile(
        name: profile?['name'] is String
            ? profile!['name'] as String
            : user.displayName,
        email: profile?['email'] is String
            ? profile!['email'] as String
            : user.email,
      );

      final interests = profile?['interests'];
      if (interests is List) {
        for (final interest in interests) {
          if (!sessionIsCurrent()) return;
          if (interest is String &&
              !state.selectedTracks.contains(interest)) {
            state.toggleTrack(interest);
          }
        }
      }

      final skills = profile?['skills'];
      if (skills is List) {
        for (final item in skills) {
          if (!sessionIsCurrent()) return;
          if (item is Map) {
            final name = item['name'];
            final level = item['level'];
            final track = item['track'];
            if (name is String && level is num) {
              state.setSkillLevel(
                name,
                level.toInt(),
                track: track is String ? track : null,
              );
            }
          }
        }
      }
    } catch (_) {
      // Authentication remains available during a temporary profile outage.
      // Apply only the Firebase Auth identity as a safe fallback.
      if (sessionIsCurrent()) {
        state.updateProfile(name: user.displayName, email: user.email);
      }
    }
  }

  static Future<void> saveFrom(CairnAppState state, User user) async {
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
      {
        'interests': state.selectedTracks.toList()..sort(),
        'skills': state.skills
            .map(
              (skill) => {
                'name': skill.name,
                'level': skill.level,
                'track': skill.track,
                'source': 'self_reported',
              },
            )
            .toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
