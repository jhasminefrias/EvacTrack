import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/constants.dart';
import '../models/user_profile.dart';

class AuthFailure implements Exception {
  final String message;
  AuthFailure(this.message);
  @override
  String toString() => message;
}

class AuthService {
  AuthService({this.demoMode = false});

  final bool demoMode;

  late final FirebaseAuth _auth = FirebaseAuth.instance;
  late final FirebaseFirestore _db = FirebaseFirestore.instance;

  // In-memory state used only when Firebase is not yet configured (demoMode).
  String? _demoUid;
  final StreamController<String?> _demoUidController =
      StreamController<String?>.broadcast();
  final Map<String, ({String password, UserProfile profile})> _demoAccounts = {
    'admin': (
      password: 'admin123',
      profile: const UserProfile(
        uid: 'demo-admin',
        username: 'admin',
        displayName: 'L. Mendoza (Admin)',
        role: AppConstants.roleAdmin,
        activeStatus: true,
      ),
    ),
  };

  /// Usernames are mapped to a hidden email so we can use Firebase Auth.
  static String toEmail(String username) =>
      '${username.trim().toLowerCase()}@${AppConstants.emailDomain}';

  Stream<String?> get uidChanges {
    if (demoMode) {
      return (() async* {
        yield _demoUid;
        yield* _demoUidController.stream;
      })();
    }
    return _auth.authStateChanges().map((u) => u?.uid);
  }

  Stream<UserProfile?> profileStream(String uid) async* {
    if (demoMode) {
      for (final entry in _demoAccounts.values) {
        if (entry.profile.uid == uid) {
          yield entry.profile;
          return;
        }
      }
      yield null;
      return;
    }

    yield* _db.collection('users').doc(uid).snapshots().map(
          (doc) => doc.exists ? UserProfile.fromDoc(doc) : null,
        );
  }

  Future<void> signIn(String username, String password) async {
    final normalized = username.trim().toLowerCase();

    if (demoMode) {
      final account = _demoAccounts[normalized];
      if (account == null || account.password != password) {
        throw AuthFailure('Incorrect username or password.');
      }
      if (!account.profile.activeStatus) {
        throw AuthFailure(
          'Your account is waiting for administrator approval.',
        );
      }
      _demoUid = account.profile.uid;
      _demoUidController.add(_demoUid);
      return;
    }

    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: toEmail(username),
        password: password,
      );
      final doc = await _db.collection('users').doc(cred.user!.uid).get();
      final active = doc.exists && (doc.data()?['activeStatus'] == true);
      if (!active) {
        await _auth.signOut();
        throw AuthFailure(
          'Your account is waiting for administrator approval.',
        );
      }
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-credential':
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-email':
          throw AuthFailure('Incorrect username or password.');
        case 'too-many-requests':
          throw AuthFailure('Too many attempts. Please try again later.');
        case 'network-request-failed':
          throw AuthFailure('No internet connection.');
        default:
          throw AuthFailure('Sign-in failed (${e.code}).');
      }
    }
  }

  /// Creates a PENDING account. An administrator must activate it
  /// (users/{uid}.activeStatus = true) before it can sign in.
  Future<void> signUp({
    required String displayName,
    required String username,
    required String password,
  }) async {
    final normalized = username.trim().toLowerCase();

    if (demoMode) {
      if (_demoAccounts.containsKey(normalized)) {
        throw AuthFailure('That username is already taken.');
      }
      if (password.length < 6) {
        throw AuthFailure('Password must be at least 6 characters.');
      }
      _demoAccounts[normalized] = (
        password: password,
        profile: UserProfile(
          uid: 'demo-$normalized',
          username: normalized,
          displayName: displayName.trim(),
          role: AppConstants.roleStaff,
          activeStatus: false,
        ),
      );
      return;
    }

    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: toEmail(username),
        password: password,
      );
      await _db.collection('users').doc(cred.user!.uid).set({
        'username': normalized,
        'displayName': displayName.trim(),
        'role': AppConstants.roleStaff,
        'assignedCenterId': null,
        'activeStatus': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          throw AuthFailure('That username is already taken.');
        case 'weak-password':
          throw AuthFailure('Password must be at least 6 characters.');
        case 'network-request-failed':
          throw AuthFailure('No internet connection.');
        default:
          throw AuthFailure('Sign-up failed (${e.code}).');
      }
    }
  }

  Future<void> signOut() async {
    if (demoMode) {
      _demoUid = null;
      _demoUidController.add(null);
      return;
    }
    await _auth.signOut();
  }

  void dispose() {
    _demoUidController.close();
  }
}
