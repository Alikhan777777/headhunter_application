import 'package:headhunter/data/database/headhunter_db.dart';
import 'package:test/test.dart';

void main() {
  group('Job', () {
    test('can instantiate', () {
      // Arrange
      late Job instance;
      // Act
      instance = const Job();
      // Assert
      expect(instance, isNotNull);
    });

    test('can set default properties', () {
      // Arrange / Act
      const instance = Job();
      // Assert
      expect(instance.id, isNull);
      expect(instance.title, equals(''));
      expect(instance.company, equals(''));
      expect(instance.location, equals(''));
      expect(instance.description, equals(''));
      expect(instance.salary, equals(''));
      expect(instance.isBookmarked, isFalse);
      expect(instance.appliedAt, isNull);
    });

    test('can receive parameters', () {
      // Arrange
      const id = 1;
      const title = 'Senior Flutter Developer';
      const company = 'TechVision Inc';
      const location = 'San Francisco, CA';
      const description = 'Build mobile apps.';
      const salary = r'$120,000 - $160,000';
      const isBookmarked = true;
      final appliedAt = DateTime(2026, 5, 11);
      // Act
      final instance = Job(
        id: id,
        title: title,
        company: company,
        location: location,
        description: description,
        salary: salary,
        isBookmarked: isBookmarked,
        appliedAt: appliedAt,
      );
      // Assert
      expect(instance.id, equals(id));
      expect(instance.title, equals(title));
      expect(instance.company, equals(company));
      expect(instance.location, equals(location));
      expect(instance.description, equals(description));
      expect(instance.salary, equals(salary));
      expect(instance.isBookmarked, equals(isBookmarked));
      expect(instance.appliedAt, equals(appliedAt));
    });

    test('can instantiate from JSON', () {
      // Arrange
      final jsonMap = <String, dynamic>{
        'id': 1,
        'title': 'Senior Flutter Developer',
        'company': 'TechVision Inc',
        'location': 'San Francisco, CA',
        'description': 'Build mobile apps.',
        'salary': r'$120,000 - $160,000',
        'is_bookmarked': true,
        'applied_at': '2026-05-11T00:00:00.000',
      };
      // Act
      final instance = Job.fromJson(jsonMap);
      // Assert
      expect(instance.id, equals(1));
      expect(instance.title, equals('Senior Flutter Developer'));
      expect(instance.company, equals('TechVision Inc'));
      expect(instance.location, equals('San Francisco, CA'));
      expect(instance.description, equals('Build mobile apps.'));
      expect(instance.salary, equals(r'$120,000 - $160,000'));
      expect(instance.isBookmarked, isTrue);
      expect(instance.appliedAt, equals(DateTime(2026, 5, 11)));
    });
  });
}
