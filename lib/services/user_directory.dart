import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_role.dart';

/// Loads other signed-in users from Firestore for starting chats.
class UserDirectory {
  UserDirectory({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<UserProfile>> watchUsersWithRole(
    UserRole role, {
    String? excludeUserId,
  }) {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: role.storageKey)
        .snapshots()
        .map((snapshot) {
      final profiles = <UserProfile>[];
      for (final doc in snapshot.docs) {
        final profile = _profileFromDoc(doc);
        if (profile == null) continue;
        if (excludeUserId != null && profile.uid == excludeUserId) continue;
        profiles.add(profile);
      }
      profiles.sort(
        (a, b) => a.displayName.toLowerCase().compareTo(
              b.displayName.toLowerCase(),
            ),
      );
      return profiles;
    });
  }

  Future<UserProfile?> fetchUser(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return _profileFromDoc(doc);
  }

  UserProfile? _profileFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) return null;
    final role = UserRole.fromStorageKey(data['role'] as String?);
    if (role == null) return null;
    final email = (data['email'] as String?)?.trim() ?? '';
    final name = (data['displayName'] as String?)?.trim();
    return UserProfile(
      uid: doc.id,
      email: email,
      displayName: name != null && name.isNotEmpty ? name : email,
      role: role,
    );
  }
}
