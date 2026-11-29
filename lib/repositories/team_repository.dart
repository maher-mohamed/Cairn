import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/team_record.dart';

/// Firestore access for recruiting teams, memberships, and join requests.
///
/// Capacity and membership changes are performed in transactions. Firestore
/// security rules must independently enforce the same invariants; client-side
/// checks are never treated as authorization.
class TeamRepository {
  TeamRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _teams =>
      _firestore.collection('teams');

  User get _currentUser {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('You must be signed in to use teams.');
    }
    return user;
  }

  /// Public recruiting directory. Team membership is fetched separately.
  Stream<List<TeamRecord>> watchOpenTeams({int limit = 50}) {
    final safeLimit = limit.clamp(1, 100).toInt();
    return _teams
        .where('status', isEqualTo: 'recruiting')
        .limit(safeLimit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(TeamRecord.fromDocument)
              .toList(growable: false),
        );
  }

  /// Teams where the signed-in user has an active membership, including teams
  /// created by the user. The membership index is queried by UID so a user can
  /// participate in several teams without a single-team profile field.
  Stream<List<TeamRecord>> watchMyTeams() {
    final uid = _currentUser.uid;
    return _firestore
        .collectionGroup('members')
        .where('uid', isEqualTo: uid)
        .snapshots()
        .asyncMap((snapshot) async {
          final teamRefs = snapshot.docs
              .where((member) => member.data()['memberStatus'] == 'active')
              .map((member) => member.reference.parent.parent)
              .whereType<DocumentReference<Map<String, dynamic>>>()
              .toSet();
          final teamSnapshots = await Future.wait(
            teamRefs.map((reference) => reference.get()),
          );
          return teamSnapshots
              .where((team) => team.exists)
              .map(TeamRecord.fromDocument)
              .toList(growable: false);
        });
  }

  Stream<TeamRecord?> watchTeam(String teamId) {
    return _teams.doc(teamId).snapshots().map(
          (document) =>
              document.exists ? TeamRecord.fromDocument(document) : null,
        );
  }

  Stream<List<TeamMemberRecord>> watchMembers(String teamId) {
    return _teams
        .doc(teamId)
        .collection('members')
        .where('memberStatus', isEqualTo: 'active')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(TeamMemberRecord.fromDocument)
              .toList(growable: false),
        );
  }

  Stream<List<TeamJoinRequestRecord>> watchPendingRequests(String teamId) {
    return _teams
        .doc(teamId)
        .collection('joinRequests')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(TeamJoinRequestRecord.fromDocument)
              .toList(growable: false),
        );
  }

  Stream<TeamJoinRequestRecord?> watchMyRequest(String teamId) {
    final user = _currentUser;
    return _teams
        .doc(teamId)
        .collection('joinRequests')
        .doc(user.uid)
        .snapshots()
        .map(
          (document) => document.exists
              ? TeamJoinRequestRecord.fromDocument(document)
              : null,
        );
  }

  /// Creates a recruiting team and its creator membership atomically.
  Future<TeamRecord> createTeam({
    required String name,
    required int maxMembers,
  }) async {
    final user = _currentUser;
    final cleanName = name.trim();
    if (cleanName.length < 3 || cleanName.length > 48) {
      throw ArgumentError.value(name, 'name', 'Use 3 to 48 characters.');
    }
    if (maxMembers < 2 || maxMembers > 6) {
      throw ArgumentError.value(maxMembers, 'maxMembers', 'Must be 2 to 6.');
    }

    final teamRef = _teams.doc();
    final memberRef = teamRef.collection('members').doc(user.uid);
    final now = FieldValue.serverTimestamp();

    final batch = _firestore.batch();
    batch.set(teamRef, {
      'name': cleanName,
      'creatorId': user.uid,
      'status': 'recruiting',
      'maxMembers': maxMembers,
      'memberCount': 1,
      'createdAt': now,
      'updatedAt': now,
    });
    batch.set(memberRef, {
      'uid': user.uid,
      'displayName': _displayName(user),
      'role': 'creator',
      'memberStatus': 'active',
      'joinedAt': now,
    });
    await batch.commit();

    return TeamRecord(
      id: teamRef.id,
      name: cleanName,
      creatorId: user.uid,
      status: 'recruiting',
      maxMembers: maxMembers,
      memberCount: 1,
      createdAt: null,
      updatedAt: null,
    );
  }

  /// Creates or reopens the signed-in user's single request for this team.
  /// A transaction prevents duplicate requests and checks current capacity.
  Future<void> requestToJoin(
    String teamId, {
    String? message,
  }) async {
    final user = _currentUser;
    final teamRef = _teams.doc(teamId);
    final memberRef = teamRef.collection('members').doc(user.uid);
    final requestRef = teamRef.collection('joinRequests').doc(user.uid);

    await _firestore.runTransaction((transaction) async {
      final teamSnapshot = await transaction.get(teamRef);
      final memberSnapshot = await transaction.get(memberRef);
      final requestSnapshot = await transaction.get(requestRef);

      if (!teamSnapshot.exists) {
        throw StateError('This team no longer exists.');
      }
      final team = teamSnapshot.data()!;
      if (team['status'] != 'recruiting') {
        throw StateError('This team is not accepting requests.');
      }
      if (team['creatorId'] == user.uid || memberSnapshot.exists) {
        throw StateError('You are already a member of this team.');
      }

      final memberCount = (team['memberCount'] as num?)?.toInt() ?? 0;
      final maxMembers = (team['maxMembers'] as num?)?.toInt() ?? 0;
      if (memberCount >= maxMembers) {
        throw StateError('This team is full.');
      }

      if (requestSnapshot.exists &&
          requestSnapshot.data()?['status'] == 'pending') {
        throw StateError('You already have a pending request.');
      }

      final now = FieldValue.serverTimestamp();
      final existingCreatedAt = requestSnapshot.exists
          ? requestSnapshot.data()!['createdAt']
          : null;
      transaction.set(
        requestRef,
        {
          'applicantId': user.uid,
          'displayName': _displayName(user),
          'status': 'pending',
          'message': message?.trim(),
          'createdAt': existingCreatedAt ?? now,
          'updatedAt': now,
          'decisionBy': FieldValue.delete(),
          'decisionAt': FieldValue.delete(),
        },
        SetOptions(merge: true),
      );
    });
  }

  /// Only the creator can decide. Approval creates membership and increments
  /// capacity in the same transaction as changing the request status.
  Future<void> reviewJoinRequest({
    required String teamId,
    required String applicantId,
    required bool approve,
  }) async {
    final user = _currentUser;
    final teamRef = _teams.doc(teamId);
    final requestRef = teamRef.collection('joinRequests').doc(applicantId);
    final memberRef = teamRef.collection('members').doc(applicantId);

    await _firestore.runTransaction((transaction) async {
      final teamSnapshot = await transaction.get(teamRef);
      final requestSnapshot = await transaction.get(requestRef);
      final memberSnapshot = await transaction.get(memberRef);

      if (!teamSnapshot.exists || !requestSnapshot.exists) {
        throw StateError('The team or join request no longer exists.');
      }

      final team = teamSnapshot.data()!;
      final request = requestSnapshot.data()!;
      if (team['creatorId'] != user.uid) {
        throw StateError('Only the team creator can review requests.');
      }
      if (request['applicantId'] != applicantId ||
          request['status'] != 'pending') {
        throw StateError('This request has already been reviewed.');
      }

      if (approve) {
        final memberCount = (team['memberCount'] as num?)?.toInt() ?? 0;
        final maxMembers = (team['maxMembers'] as num?)?.toInt() ?? 0;
        if (team['status'] != 'recruiting' || memberCount >= maxMembers) {
          throw StateError('The team is full or no longer recruiting.');
        }
        if (memberSnapshot.exists) {
          throw StateError('This user is already a team member.');
        }

        transaction.set(memberRef, {
          'uid': applicantId,
          'displayName': request['displayName'] ?? 'Cairn member',
          'role': 'member',
          'memberStatus': 'active',
          'joinedAt': FieldValue.serverTimestamp(),
        });
        transaction.update(teamRef, {
          'memberCount': memberCount + 1,
          'lastAddedMemberUid': applicantId,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      transaction.update(requestRef, {
        'status': approve ? 'accepted' : 'declined',
        'decisionBy': user.uid,
        'decisionAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  String _displayName(User user) {
    final name = user.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final email = user.email?.trim();
    if (email != null && email.isNotEmpty) return email.split('@').first;
    return 'Cairn member';
  }
}
