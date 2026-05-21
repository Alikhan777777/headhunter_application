import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/persistence_service.dart';
import 'user_role.dart';

class UserDao extends ChangeNotifier {
  UserDao({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance {
    _auth.authStateChanges().listen(_onAuthStateChanged);
    _restoreSessionIfNeeded();
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  UserProfile? _profile;
  UserRole? _cachedRole;
  bool _profileLoaded = false;
  bool _authHandlerPaused = false;

  UserProfile? get profile => _profile;

  bool get isProfileLoaded => _profileLoaded;

  bool isLoggedIn() => _auth.currentUser != null;

  String? userId() => _auth.currentUser?.uid;

  String? email() => _auth.currentUser?.email;

  UserRole? role() => _profile?.role ?? _cachedRole;

  bool get isRecruiter => role() == UserRole.recruiter;

  bool get isEmployee => role() == UserRole.employee;

  String displayName() {
    if (_profile != null && _profile!.displayName.isNotEmpty) {
      return _profile!.displayName;
    }
    final user = _auth.currentUser;
    if (user?.displayName != null && user!.displayName!.trim().isNotEmpty) {
      return user.displayName!.trim();
    }
    final mail = user?.email;
    if (mail != null && mail.contains('@')) {
      return mail.split('@').first;
    }
    return 'User';
  }

  /// Wait until profile (and role) is resolved after sign-in / sign-up.
  Future<void> waitForProfile({Duration timeout = const Duration(seconds: 5)}) async {
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      if (_profileLoaded && role() != null) return;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  Future<T> _pauseAuthHandler<T>(Future<T> Function() action) async {
    _authHandlerPaused = true;
    try {
      return await action();
    } finally {
      _authHandlerPaused = false;
    }
  }

  Future<void> _restoreSessionIfNeeded() async {
    final user = _auth.currentUser;
    if (user == null) {
      _profileLoaded = true;
      return;
    }
    await _hydrateProfile(user.uid);
    _profileLoaded = true;
    notifyListeners();
    await _refreshProfileFromFirestore(user.uid);
    _profileLoaded = true;
    notifyListeners();
  }

  Future<void> _onAuthStateChanged(User? user) async {
    if (_authHandlerPaused) return;

    if (user == null) {
      _profile = null;
      _cachedRole = null;
      _profileLoaded = true;
      await PersistenceService.clearUserProfile();
      notifyListeners();
      return;
    }

    final uid = user.uid;

    if (_profile?.uid == uid && _profile?.role != null) {
      _profileLoaded = true;
      notifyListeners();
      await _refreshProfileFromFirestore(uid);
      notifyListeners();
      return;
    }

    _profileLoaded = false;
    notifyListeners();

    await _hydrateProfile(uid);
    notifyListeners();

    await _refreshProfileFromFirestore(uid);

    _profileLoaded = true;
    notifyListeners();
  }

  Future<void> _hydrateProfile(String uid) async {
    final local = await PersistenceService.loadUserProfile();
    if (local != null && local['uid'] == uid) {
      final role = UserRole.fromStorageKey(local['role']);
      if (role != null) {
        _applyInMemory(
          UserProfile(
            uid: uid,
            email: local['email']!.isNotEmpty
                ? local['email']!
                : (_auth.currentUser?.email ?? ''),
            displayName: local['displayName']!.isNotEmpty
                ? local['displayName']!
                : displayName(),
            role: role,
          ),
        );
        return;
      }
    }

    final roleKey = await PersistenceService.loadUserRole();
    final role = UserRole.fromStorageKey(roleKey);
    if (role != null) {
      _applyInMemory(
        UserProfile(
          uid: uid,
          email: _auth.currentUser?.email ?? '',
          displayName: displayName(),
          role: role,
        ),
      );
    }
  }

  void _applyInMemory(UserProfile profile) {
    _profile = profile;
    _cachedRole = profile.role;
  }

  Future<void> _persistProfile(UserProfile profile) async {
    _applyInMemory(profile);
    await PersistenceService.saveUserProfile(
      uid: profile.uid,
      email: profile.email,
      displayName: profile.displayName,
      roleKey: profile.role.storageKey,
    );
  }

  Future<void> _refreshProfileFromFirestore(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) return;

      final data = doc.data();
      if (data == null) return;

      final role = _parseRoleFromFirestore(data['role']);
      if (role == null) {
        debugPrint(
          'UserDao: users/$uid has invalid role field: ${data['role']}',
        );
        return;
      }

      final profile = UserProfile(
        uid: uid,
        email: (data['email'] as String?) ?? _auth.currentUser?.email ?? '',
        displayName: _readDisplayName(data),
        role: role,
      );
      await _persistProfile(profile);
    } catch (e, st) {
      debugPrint('UserDao: Firestore profile load failed: $e\n$st');
    }
  }

  UserRole? _parseRoleFromFirestore(dynamic value) {
    if (value == null) return null;
    final key = value.toString().trim().toLowerCase();
    return UserRole.fromStorageKey(key);
  }

  String _readDisplayName(Map<String, dynamic> data) {
    final fromDoc = (data['displayName'] as String?)?.trim();
    if (fromDoc != null && fromDoc.isNotEmpty) return fromDoc;
    return displayName();
  }

  Future<void> _writeProfileToFirestore(UserProfile profile) async {
    await _firestore.collection('users').doc(profile.uid).set({
      'email': profile.email,
      'displayName': profile.displayName,
      'role': profile.role.storageKey,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<String?> signup({
    required String email,
    required String password,
    required String displayName,
    required UserRole role,
  }) async {
    final trimmedName = displayName.trim();
    if (trimmedName.isEmpty) return 'Please enter your name';

    return _pauseAuthHandler(() async {
      try {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        final user = credential.user;
        if (user == null) return 'Sign up failed';

        final profile = UserProfile(
          uid: user.uid,
          email: email.trim(),
          displayName: trimmedName,
          role: role,
        );

        await _persistProfile(profile);

        try {
          await _writeProfileToFirestore(profile);
        } catch (e, st) {
          debugPrint('UserDao: Firestore profile write failed: $e\n$st');
          return 'Account created, but could not save role to cloud. '
              'Check Firestore rules, then try signing in again.';
        }

        await user.updateDisplayName(trimmedName);

        _profileLoaded = true;
        notifyListeners();
        return null;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'weak-password') return 'Password is too weak';
        if (e.code == 'email-already-in-use') {
          return 'Email is already in use. Sign in instead.';
        }
        return e.message ?? 'Sign up failed';
      } catch (e) {
        debugPrint('UserDao: signup failed: $e');
        return 'Sign up failed: $e';
      }
    });
  }

  Future<String?> login(
    String email,
    String password, {
    UserRole? roleIfProfileMissing,
  }) async {
    return _pauseAuthHandler(() async {
      try {
        await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        final uid = _auth.currentUser?.uid;
        if (uid == null) return 'Sign in failed';

        await _hydrateProfile(uid);
        await _refreshProfileFromFirestore(uid);

        if (_profile == null && roleIfProfileMissing != null) {
          final profile = UserProfile(
            uid: uid,
            email: email.trim(),
            displayName: displayName(),
            role: roleIfProfileMissing,
          );
          await _persistProfile(profile);
          try {
            await _writeProfileToFirestore(profile);
          } catch (e, st) {
            debugPrint('UserDao: backfill write failed: $e\n$st');
          }
        }

        if (_profile == null || role() == null) {
          return 'No role on this account. Sign up with a new email and '
              'choose Recruiter or Employee, or add a users/$uid document '
              'in Firestore with role "recruiter" or "employee".';
        }

        _profileLoaded = true;
        notifyListeners();
        return null;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'invalid-email') return 'Invalid email address';
        if (e.code == 'user-not-found') return 'User not found';
        if (e.code == 'wrong-password') return 'Wrong password';
        if (e.code == 'invalid-credential') {
          return 'Invalid email or password';
        }
        return e.message ?? 'Login failed';
      } catch (e) {
        debugPrint('UserDao: login failed: $e');
        return 'Login failed: $e';
      }
    });
  }

  Future<void> logout() async {
    await _auth.signOut();
    _profile = null;
    _cachedRole = null;
    _profileLoaded = true;
    await PersistenceService.clearUserProfile();
    notifyListeners();
  }
}
