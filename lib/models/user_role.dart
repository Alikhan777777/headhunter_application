enum UserRole {
  recruiter('recruiter', 'Recruiter', 'Hire and manage candidates'),
  employee('employee', 'Employee', 'Find jobs and apply');

  const UserRole(this.storageKey, this.label, this.description);

  final String storageKey;
  final String label;
  final String description;

  static UserRole? fromStorageKey(String? key) {
    if (key == null) return null;
    for (final role in UserRole.values) {
      if (role.storageKey == key) return role;
    }
    return null;
  }
}

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
  });

  final String uid;
  final String email;
  final String displayName;
  final UserRole role;
}
