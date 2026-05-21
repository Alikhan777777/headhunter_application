import 'package:headhunter/models/models.dart';
import 'package:headhunter/utils/job_search.dart';
import 'package:test/test.dart';

void main() {
  const testCompanies = [
    Company(
      '1',
      'TechVision Inc',
      'Tech & Software',
      '123 Innovation Drive',
      'Software',
      'assets/companies/techvision.webp',
      2.1,
      4.8,
      [
        JobPosition(
          name: 'Senior Flutter Developer',
          description: 'Build mobile apps with Flutter.',
          salaryRange: r'$120,000 - $160,000',
          imageUrl: 'assets/job_roles/flutter.webp',
        ),
        JobPosition(
          name: 'Backend Engineer',
          description: 'Develop APIs with Node.js.',
          salaryRange: r'$110,000 - $150,000',
          imageUrl: 'assets/job_roles/backend.webp',
        ),
      ],
    ),
    Company(
      '2',
      'DataFlow Systems',
      'Data Science & AI',
      '456 Data Park',
      'Data Science',
      'assets/companies/dataflow.webp',
      3.5,
      4.7,
      [
        JobPosition(
          name: 'ML Engineer',
          description: 'Develop machine learning models.',
          salaryRange: r'$130,000 - $180,000',
          imageUrl: 'assets/job_roles/ml.webp',
        ),
      ],
    ),
  ];

  group('Search Function', () {
    test('can return all jobs when query is empty', () {
      // Arrange
      const query = '';
      // Act
      final result = filterJobs(companies: testCompanies, searchQuery: query);
      // Assert
      expect(result, hasLength(3));
      expect(result.map((entry) => entry.value.name), contains('ML Engineer'));
    });

    test('can search by job title', () {
      // Arrange
      const query = 'flutter';
      // Act
      final result = filterJobs(companies: testCompanies, searchQuery: query);
      // Assert
      expect(result, hasLength(1));
      expect(result.first.value.name, equals('Senior Flutter Developer'));
    });

    test('can search by company name', () {
      // Arrange
      const query = 'dataflow';
      // Act
      final result = filterJobs(companies: testCompanies, searchQuery: query);
      // Assert
      expect(result, hasLength(1));
      expect(result.first.key.name, equals('DataFlow Systems'));
      expect(result.first.value.name, equals('ML Engineer'));
    });

    test('can search case-insensitively and trim whitespace', () {
      // Arrange
      const query = '  NODE.JS  ';
      // Act
      final result = filterJobs(companies: testCompanies, searchQuery: query);
      // Assert
      expect(result, hasLength(1));
      expect(result.first.value.name, equals('Backend Engineer'));
    });

    test('can combine category and search query', () {
      // Arrange
      const selectedCategory = 'mobile';
      const query = 'techvision';
      // Act
      final result = filterJobs(
        companies: testCompanies,
        selectedCategory: selectedCategory,
        searchQuery: query,
      );
      // Assert
      expect(result, hasLength(1));
      expect(result.first.value.name, equals('Senior Flutter Developer'));
    });

    test('can return an empty list when no jobs match', () {
      // Arrange
      const query = 'product manager';
      // Act
      final result = filterJobs(companies: testCompanies, searchQuery: query);
      // Assert
      expect(result, isEmpty);
    });
  });
}
