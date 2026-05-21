import 'package:drift/drift.dart';
import 'package:drift/web.dart';

DatabaseConnection connect() {
  // Persists in the browser (IndexedDB).
  final executor = WebDatabase('headhunter');
  return DatabaseConnection(executor);
}

