import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../state/cairn_app_state.dart';

/// Reads and writes the signed-in user's profile document.
class FirebaseProfileService {
  FirebaseProfileService._();

  static Future<void> loadInto(CairnAppState state, User user) async {
    state.updateProfile(
      name: user.displayName,
      email: user.email,
    );

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 5));
      if (!snapshot.exists) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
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
        return;
      }

      final profile = snapshot.data();
      if (profile == null) return;

      final savedName = profile['name'];
      state.updateProfile(
        name: savedName is String ? savedName : user.displayName,
        email: profile['email'] is String
            ? profile['email'] as String
            : user.email,
      );

      final interests = profile['interests'];
      if (interests is List) {
        for (final interest in interests) {
          if (interest is String &&
              !state.selectedTracks.contains(interest)) {
            state.toggleTrack(interest);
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
      // A temporary profile-read failure must not prevent authentication.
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
