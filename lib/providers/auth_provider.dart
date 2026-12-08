import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service) {
    _authSub = _service.uidChanges.listen(_onAuthChanged);
  }

  final AuthService _service;
  StreamSubscription<String?>? _authSub;
  StreamSubscription<UserProfile?>? _profileSub;

  UserProfile? profile;
  bool initializing = true;

  bool get isDemoMode => _service.demoMode;
  bool get isAuthorized => profile != null && profile!.activeStatus;

  void _onAuthChanged(String? uid) {
    _profileSub?.cancel();
    _profileSub = null;

    if (uid == null) {
      profile = null;
      initializing = false;
      notifyListeners();
      return;
    }

    _profileSub = _service.profileStream(uid).listen(
      (p) {
        profile = p;
        initializing = false;
        notifyListeners();
      },
      onError: (_) {
        profile = null;
        initializing = false;
        notifyListeners();
      },
    );
  }

  Future<void> signOut() => _service.signOut();

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
