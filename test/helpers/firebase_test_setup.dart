import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:headhunter/firebase_options.dart';
import 'package:headhunter/services/functions_service.dart';

const _emulatorHost = 'localhost';
const _emulatorPort = 5001;

/// Shown when integration tests are skipped.
const functionsEmulatorSkipReason =
    'Functions emulator not reachable at $_emulatorHost:$_emulatorPort. '
    'Run: cd functions && npm run build && firebase emulators:start --only functions';

/// True if `--dart-define=RUN_FIREBASE_INTEGRATION_TESTS=true`.
bool get forceFirebaseFunctionsIntegration {
  return const bool.fromEnvironment('RUN_FIREBASE_INTEGRATION_TESTS');
}

/// True if `--dart-define=SKIP_FIREBASE_INTEGRATION_TESTS=true`.
bool get skipFirebaseFunctionsIntegration {
  return const bool.fromEnvironment('SKIP_FIREBASE_INTEGRATION_TESTS');
}

/// Probes whether the Functions emulator is listening.
Future<bool> isFunctionsEmulatorRunning({
  String host = _emulatorHost,
  int port = _emulatorPort,
}) async {
  try {
    final socket = await Socket.connect(
      host,
      port,
      timeout: const Duration(milliseconds: 800),
    );
    await socket.close();
    return true;
  } catch (_) {
    return false;
  }
}

/// Runs integration tests when the emulator is up, or when forced via dart-define.
Future<bool> shouldRunFirebaseFunctionsIntegration() async {
  if (skipFirebaseFunctionsIntegration) return false;
  if (forceFirebaseFunctionsIntegration) return true;
  return isFunctionsEmulatorRunning();
}

/// Initializes Firebase for tests and points [FunctionsService] at the emulator.
Future<FunctionsService> setUpFunctionsEmulator({
  String host = _emulatorHost,
  int port = _emulatorPort,
}) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();

  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.web);
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') rethrow;
  }

  final service = FunctionsService();
  service.useEmulator(host: host, port: port);
  return service;
}
