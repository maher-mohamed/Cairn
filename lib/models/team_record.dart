import 'package:cloud_firestore/cloud_firestore.dart';

/// Persisted team data. UI-only presentation fields are deliberately excluded.
class TeamRecord {
  const TeamRecord({
    required this.id,
    required this.name,
    required this.creatorId,
    required this.status,
    required this.maxMembers,
    required this.memberCount,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String creatorId;
  final String status;
  final int maxMembers;
  final int memberCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isRecruiting => status == 'recruiting';
  bool get isFull => memberCount >= maxMembers;

  factory TeamRecord.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    if (data == null) {
      throw FormatException('Team document ${document.id} has no data.');
    }

    return TeamRecord(
      id: document.id,
      name: _requiredString(data, 'name'),
      creatorId: _requiredString(data, 'creatorId'),
      status: _requiredString(data, 'status'),
      maxMembers: _requiredInt(data, 'maxMembers'),
      memberCount: _requiredInt(data, 'memberCount'),
      createdAt: _dateTime(data['createdAt']),
      updatedAt: _dateTime(data['updatedAt']),
    );
  }
}

/// Membership is a separate document so a user can belong to many teams.
class TeamMemberRecord {
  const TeamMemberRecord({
    required this.uid,
    required this.displayName,
    required this.role,
    required this.joinedAt,
    required this.memberStatus,
  });

  final String uid;
  final String displayName;
  final String role;
  final DateTime? joinedAt;
  final String memberStatus;

  factory TeamMemberRecord.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    if (data == null) {
      throw FormatException('Member document ${document.id} has no data.');
    }

    return TeamMemberRecord(
      uid: document.id,
      displayName: _requiredString(data, 'displayName'),
      role: _requiredString(data, 'role'),
      joinedAt: _dateTime(data['joinedAt']),
      memberStatus: _requiredString(data, 'memberStatus'),
    );
  }
}

/// One applicant can have at most one request document per team (document ID
/// is the applicant UID), which makes duplicate pending requests impossible.
class TeamJoinRequestRecord {
  const TeamJoinRequestRecord({
    required this.applicantId,
    required this.displayName,
    required this.status,
    required this.message,
    required this.createdAt,
    required this.updatedAt,
    this.decisionBy,
    this.decisionAt,
  });

  final String applicantId;
  final String displayName;
  final String status;
  final String? message;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? decisionBy;
  final DateTime? decisionAt;

  factory TeamJoinRequestRecord.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    if (data == null) {
      throw FormatException('Join request ${document.id} has no data.');
    }

    return TeamJoinRequestRecord(
      applicantId: _requiredString(data, 'applicantId'),
      displayName: _requiredString(data, 'displayName'),
      status: _requiredString(data, 'status'),
      message: data['message'] is String ? data['message'] as String : null,
      createdAt: _dateTime(data['createdAt']),
      updatedAt: _dateTime(data['updatedAt']),
      decisionBy:
          data['decisionBy'] is String ? data['decisionBy'] as String : null,
      decisionAt: _dateTime(data['decisionAt']),
    );
  }
}

String _requiredString(Map<String, dynamic> data, String key) {
  final value = data[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Missing or invalid team field: $key');
  }
  return value;
}

int _requiredInt(Map<String, dynamic> data, String key) {
  final value = data[key];
  if (value is! num || !value.isFinite) {
    throw FormatException('Missing or invalid team field: $key');
  }
  return value.toInt();
}

DateTime? _dateTime(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return null;
}
