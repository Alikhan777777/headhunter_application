import 'package:headhunter/models/job_appointment.dart';
import 'package:test/test.dart';

void main() {
  group('JobAppointment', () {
    test('can instantiate', () {
      // Arrange
      late JobAppointment instance;
      // Act
      instance = const JobAppointment();
      // Assert
      expect(instance, isNotNull);
    });

    test('can set default properties', () {
      // Arrange / Act
      const instance = JobAppointment();
      // Assert
      expect(instance.jobId, equals(''));
      expect(instance.scheduledAt, isNull);
    });

    test('can receive parameters', () {
      // Arrange
      const jobId = 'job-1';
      final scheduledAt = DateTime(2026, 5, 11, 9);
      // Act
      final instance = JobAppointment(jobId: jobId, scheduledAt: scheduledAt);
      // Assert
      expect(instance.jobId, equals(jobId));
      expect(instance.scheduledAt, equals(scheduledAt));
    });

    test('can instantiate from JSON', () {
      // Arrange
      final jsonMap = <String, dynamic>{
        'job_id': 'job-1',
        'scheduled_at': '2026-05-11T09:00:00.000',
      };
      // Act
      final instance = JobAppointment.fromJson(jsonMap);
      // Assert
      expect(instance.jobId, equals('job-1'));
      expect(instance.scheduledAt, equals(DateTime(2026, 5, 11, 9)));
    });
  });
}
