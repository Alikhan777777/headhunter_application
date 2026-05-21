import 'package:headhunter/models/company.dart';
import 'package:test/test.dart';

void main() {
  group('Company', () {
    test('can instantiate', () {
      // Arrange
      late Company instance;
      // Act
      instance = const Company();
      // Assert
      expect(instance, isNotNull);
    });

    test('can set default properties', () {
      // Arrange / Act
      const instance = Company();
      // Assert
      expect(instance.id, equals(''));
      expect(instance.name, equals(''));
      expect(instance.industry, equals(''));
      expect(instance.address, equals(''));
      expect(instance.attributes, equals(''));
      expect(instance.imageUrl, equals(''));
      expect(instance.distance, equals(0));
      expect(instance.rating, equals(0));
      expect(instance.jobs, equals(const <JobPosition>[]));
    });

    test('can receive parameters', () {
      // Arrange
      const id = 'company-1';
      const name = 'TechVision Inc';
      const industry = 'Tech & Software';
      const address = '123 Innovation Drive';
      const attributes = 'Software, Technology';
      const imageUrl = 'assets/companies/techvision.webp';
      const distance = 2.1;
      const rating = 4.8;
      const jobs = <JobPosition>[
        JobPosition(
          name: 'Senior Flutter Developer',
          description: 'Build mobile apps.',
          salaryRange: r'$120,000 - $160,000',
          imageUrl: 'assets/job_roles/flutter.webp',
        ),
      ];
      // Act
      const instance = Company(
        id,
        name,
        industry,
        address,
        attributes,
        imageUrl,
        distance,
        rating,
        jobs,
      );
      // Assert
      expect(instance.id, equals(id));
      expect(instance.name, equals(name));
      expect(instance.industry, equals(industry));
      expect(instance.address, equals(address));
      expect(instance.attributes, equals(attributes));
      expect(instance.imageUrl, equals(imageUrl));
      expect(instance.distance, equals(distance));
      expect(instance.rating, equals(rating));
      expect(instance.jobs, equals(jobs));
    });

    test('can instantiate from JSON', () {
      // Arrange
      final jsonMap = <String, dynamic>{
        'id': 'company-1',
        'name': 'TechVision Inc',
        'industry': 'Tech & Software',
        'address': '123 Innovation Drive',
        'attributes': 'Software, Technology',
        'image_url': 'assets/companies/techvision.webp',
        'distance': 2.1,
        'rating': 4.8,
        'jobs': [
          {
            'name': 'Senior Flutter Developer',
            'description': 'Build mobile apps.',
            'salary_range': r'$120,000 - $160,000',
            'image_url': 'assets/job_roles/flutter.webp',
          },
        ],
      };
      // Act
      final instance = Company.fromJson(jsonMap);
      // Assert
      expect(instance.id, equals('company-1'));
      expect(instance.name, equals('TechVision Inc'));
      expect(instance.industry, equals('Tech & Software'));
      expect(instance.address, equals('123 Innovation Drive'));
      expect(instance.attributes, equals('Software, Technology'));
      expect(instance.imageUrl, equals('assets/companies/techvision.webp'));
      expect(instance.distance, equals(2.1));
      expect(instance.rating, equals(4.8));
      expect(instance.jobs.first.name, equals('Senior Flutter Developer'));
    });
  });
}
