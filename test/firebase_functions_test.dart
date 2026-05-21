import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:headhunter/services/functions_service.dart';

import 'helpers/firebase_test_setup.dart';

/// Flutter tests for Cloud Functions in `functions/`.
///
/// Integration tests run automatically when the emulator is up on port 5001.
/// Or force them: `--dart-define=RUN_FIREBASE_INTEGRATION_TESTS=true`
void main() {
  var runIntegration = false;
  FunctionsService? functions;

  group('FunctionsService (unit)', () {
    test('HealthCheckResult parses emulator payload', () {
      final result = HealthCheckResult.fromMap({
        'status': 'ok',
        'uid': 'user-1',
        'timestamp': '2026-05-19T00:00:00.000Z',
      });

      expect(result.status, 'ok');
      expect(result.uid, 'user-1');
      expect(result.timestamp, isNotEmpty);
    });

    test('ValidateProfileResult parses success payload', () {
      final result = ValidateProfileResult.fromMap({
        'ok': true,
        'displayName': 'Jane',
        'role': 'employee',
      });

      expect(result.ok, isTrue);
      expect(result.displayName, 'Jane');
      expect(result.role, 'employee');
    });
  });

  group('Firebase Functions (emulator)', () {
    setUpAll(() async {
      runIntegration = await shouldRunFirebaseFunctionsIntegration();
      if (runIntegration) {
        functions = await setUpFunctionsEmulator();
      }
    });

    test('healthCheck returns status ok', () async {
      if (!runIntegration || functions == null) {
        markTestSkipped(functionsEmulatorSkipReason);
        return;
      }

      final svc = functions!;
      final result = await svc.healthCheck();
      expect(result.status, 'ok');
      expect(result.timestamp, isNotEmpty);
    });

    test('validateProfile accepts a valid employee profile', () async {
      if (!runIntegration || functions == null) {
        markTestSkipped(functionsEmulatorSkipReason);
        return;
      }

      final svc = functions!;
      final result = await svc.validateProfile(
        email: 'jane@example.com',
        displayName: '  Jane  ',
        role: 'employee',
      );
      expect(result.ok, isTrue);
      expect(result.displayName, 'Jane');
      expect(result.role, 'employee');
    });

    test('validateProfile rejects an invalid role', () async {
      if (!runIntegration || functions == null) {
        markTestSkipped(functionsEmulatorSkipReason);
        return;
      }

      final svc = functions!;
      await expectLater(
        svc.validateProfile(
          email: 'jane@example.com',
          displayName: 'Jane',
          role: 'boss',
        ),
        throwsA(isA<FirebaseFunctionsException>()),
      );
    });
  });
}
