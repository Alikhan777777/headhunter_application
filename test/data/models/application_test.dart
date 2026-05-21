import 'package:headhunter/data/database/headhunter_db.dart';
import 'package:test/test.dart';

void main() {
  group('Application', () {
    test('can instantiate', () {
      // Arrange
      late Application instance;
      // Act
      instance = const Application();
      // Assert
      expect(instance, isNotNull);
    });

    test('can set default properties', () {
      // Arrange / Act
      const instance = Application();
      // Assert
      expect(instance.id, isNull);
      expect(instance.jobId, equals(0));
      expect(instance.jobTitle, equals(''));
      expect(instance.company, equals(''));
      expect(instance.status, equals(''));
      expect(instance.appliedAt, isNull);
    });

    test('can receive parameters', () {
      // Arrange
      const id = 1;
      const jobId = 42;
      const jobTitle = 'Senior Flutter Developer';
      const company = 'TechVision Inc';
      const status = 'pending';
      final appliedAt = DateTime(2026, 5, 11);
      // Act
      final instance = Application(
        id: id,
        jobId: jobId,
        jobTitle: jobTitle,
        company: company,
        status: status,
        appliedAt: appliedAt,
      );
      // Assert
      expect(instance.id, equals(id));
      expect(instance.jobId, equals(jobId));
      expect(instance.jobTitle, equals(jobTitle));
      expect(instance.company, equals(company));
      expect(instance.status, equals(status));
      expect(instance.appliedAt, equals(appliedAt));
    });

    test('can instantiate from JSON', () {
      // Arrange
      final jsonMap = <String, dynamic>{
        'id': 1,
        'job_id': 42,
        'job_title': 'Senior Flutter Developer',
        'company': 'TechVision Inc',
        'status': 'pending',
        'applied_at': '2026-05-11T00:00:00.000',
      };
      // Act
      final instance = Application.fromJson(jsonMap);
      // Assert
      expect(instance.id, equals(1));
      expect(instance.jobId, equals(42));
      expect(instance.jobTitle, equals('Senior Flutter Developer'));
      expect(instance.company, equals('TechVision Inc'));
      expect(instance.status, equals('pending'));
      expect(instance.appliedAt, equals(DateTime(2026, 5, 11)));
    });
  });
}
