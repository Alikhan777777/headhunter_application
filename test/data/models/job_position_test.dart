import 'package:headhunter/models/company.dart';
import 'package:test/test.dart';

void main() {
  group('JobPosition', () {
    test('can instantiate', () {
      // Arrange
      late JobPosition instance;
      // Act
      instance = const JobPosition();
      // Assert
      expect(instance, isNotNull);
    });

    test('can set default properties', () {
      // Arrange / Act
      const instance = JobPosition();
      // Assert
      expect(instance.name, equals(''));
      expect(instance.description, equals(''));
      expect(instance.salaryRange, equals(''));
      expect(instance.imageUrl, equals(''));
    });

    test('can receive parameters', () {
      // Arrange
      const name = 'Backend Engineer';
      const description = 'Develop scalable APIs.';
      const salaryRange = r'$110,000 - $150,000';
      const imageUrl = 'assets/job_roles/backend.webp';
      // Act
      const instance = JobPosition(
        name: name,
        description: description,
        salaryRange: salaryRange,
        imageUrl: imageUrl,
      );
      // Assert
      expect(instance.name, equals(name));
      expect(instance.description, equals(description));
      expect(instance.salaryRange, equals(salaryRange));
      expect(instance.imageUrl, equals(imageUrl));
    });

    test('can instantiate from JSON', () {
      // Arrange
      final jsonMap = <String, dynamic>{
        'name': 'Backend Engineer',
        'description': 'Develop scalable APIs.',
        'salary_range': r'$110,000 - $150,000',
        'image_url': 'assets/job_roles/backend.webp',
      };
      // Act
      final instance = JobPosition.fromJson(jsonMap);
      // Assert
      expect(instance.name, equals('Backend Engineer'));
      expect(instance.description, equals('Develop scalable APIs.'));
      expect(instance.salaryRange, equals(r'$110,000 - $150,000'));
      expect(instance.imageUrl, equals('assets/job_roles/backend.webp'));
    });
  });
}
