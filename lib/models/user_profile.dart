import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants.dart';

class UserProfile {
  final String uid;
  final String username;
  final String displayName;
  final String role;
  final String? assignedCenterId;
  final bool activeStatus;

  const UserProfile({
    required this.uid,
    required this.username,
    required this.displayName,
    required this.role,
    required this.activeStatus,
    this.assignedCenterId,
  });

  bool get isAdmin => role == AppConstants.roleAdmin;

  factory UserProfile.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return UserProfile(
      uid: doc.id,
      username: (d['username'] ?? '') as String,
      displayName: (d['displayName'] ?? '') as String,
      role: (d['role'] ?? AppConstants.roleStaff) as String,
      assignedCenterId: d['assignedCenterId'] as String?,
      activeStatus: (d['activeStatus'] ?? false) as bool,
    );
  }
}
