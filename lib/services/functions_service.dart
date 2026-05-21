import 'package:cloud_functions/cloud_functions.dart';

/// Client for HeadHunter Cloud Functions (see `functions/src/index.ts`).
class FunctionsService {
  FunctionsService({FirebaseFunctions? functions})
      : _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFunctions _functions;

  void useEmulator({String host = 'localhost', int port = 5001}) {
    _functions.useFunctionsEmulator(host, port);
  }

  Future<HealthCheckResult> healthCheck() async {
    final result = await _functions.httpsCallable('healthCheck').call();
    return HealthCheckResult.fromMap(
      Map<String, dynamic>.from(result.data as Map),
    );
  }

  Future<ValidateProfileResult> validateProfile({
    required String email,
    required String displayName,
    required String role,
  }) async {
    final result = await _functions.httpsCallable('validateProfile').call({
      'email': email,
      'displayName': displayName,
      'role': role,
    });
    return ValidateProfileResult.fromMap(
      Map<String, dynamic>.from(result.data as Map),
    );
  }
}

class HealthCheckResult {
  const HealthCheckResult({
    required this.status,
    required this.timestamp,
    this.uid,
  });

  final String status;
  final String timestamp;
  final String? uid;

  factory HealthCheckResult.fromMap(Map<String, dynamic> map) {
    return HealthCheckResult(
      status: map['status'] as String? ?? '',
      timestamp: map['timestamp'] as String? ?? '',
      uid: map['uid'] as String?,
    );
  }
}

class ValidateProfileResult {
  const ValidateProfileResult({
    required this.ok,
    required this.displayName,
    required this.role,
  });

  final bool ok;
  final String displayName;
  final String role;

  factory ValidateProfileResult.fromMap(Map<String, dynamic> map) {
    return ValidateProfileResult(
      ok: map['ok'] as bool? ?? false,
      displayName: map['displayName'] as String? ?? '',
      role: map['role'] as String? ?? '',
    );
  }
}
