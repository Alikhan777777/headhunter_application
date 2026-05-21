import 'package:headhunter/data/database/headhunter_db.dart';
import 'package:headhunter/data/repositories/db_repository.dart';
import 'package:headhunter/models/models.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:test/test.dart';

import 'headhunter_repository_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<HeadhunterDatabase>(),
  MockSpec<JobDao>(),
  MockSpec<CandidateDao>(),
  MockSpec<ApplicationDao>(),
])
void main() {
  final mockDb = MockHeadhunterDatabase();
  final mockJobDao = MockJobDao();
  final mockCandidateDao = MockCandidateDao();
  final mockApplicationDao = MockApplicationDao();

  final sampleJobs = [
    const Job(
      id: 1,
      title: 'Senior Flutter Developer',
      company: 'TechVision Inc',
      location: 'San Francisco, CA',
      description: 'Build mobile apps.',
      salary: r'$120,000 - $160,000',
      isBookmarked: true,
    ),
    const Job(
      id: 2,
      title: 'Backend Engineer',
      company: 'DataFlow Systems',
      location: 'Seattle, WA',
      description: 'Build APIs.',
      salary: r'$110,000 - $150,000',
      isBookmarked: false,
    ),
  ];

  final sampleCandidates = [
    const Candidate(
      id: '1',
      firstName: 'Alice',
      lastName: 'Johnson',
      headline: 'Senior Flutter Developer',
      profileImageUrl: 'assets/profile_pics/profile_1.png',
      skills: ['Flutter', 'Dart'],
    ),
    const Candidate(
      id: '2',
      firstName: 'Robert',
      lastName: 'Chen',
      headline: 'Full Stack Developer',
      profileImageUrl: 'assets/profile_pics/profile_1.png',
      skills: ['React', 'Node.js'],
    ),
  ];

  final sampleApplications = [
    Application(
      id: 1,
      jobId: 1,
      jobTitle: 'Senior Flutter Developer',
      company: 'TechVision Inc',
      status: 'pending',
      appliedAt: DateTime(2026, 5, 11),
    ),
    Application(
      id: 2,
      jobId: 2,
      jobTitle: 'Backend Engineer',
      company: 'DataFlow Systems',
      status: 'accepted',
      appliedAt: DateTime(2026, 5, 12),
    ),
  ];

  group('HeadhunterRepository', () {
    test('can instantiate', () {
      // Arrange / Act
      final repo = HeadhunterRepository(
        database: mockDb,
        jobDao: mockJobDao,
        candidateDao: mockCandidateDao,
        applicationDao: mockApplicationDao,
      );
      // Assert
      expect(repo, isNotNull);
      expect(repo.database, isNotNull);
    });

    test('can findAllJobs', () async {
      // Arrange
      final repo = HeadhunterRepository(
        database: mockDb,
        jobDao: mockJobDao,
        candidateDao: mockCandidateDao,
        applicationDao: mockApplicationDao,
      );
      await repo.init();
      when(mockJobDao.findAllJobs()).thenAnswer(
        (_) async => sampleJobs
            .map(
              (job) => DbJobData(
                id: job.id!,
                title: job.title,
                company: job.company,
                location: job.location,
                description: job.description,
                salary: job.salary,
                isBookmarked: job.isBookmarked,
                appliedAt: job.appliedAt?.toIso8601String(),
              ),
            )
            .toList(),
      );
      // Act
      final result = await repo.findAllJobs();
      // Assert
      verify(mockJobDao.findAllJobs()).called(1);
      expect(result, equals(sampleJobs));
    });

    test('can findBookmarkedJobs', () async {
      // Arrange
      final repo = HeadhunterRepository(
        database: mockDb,
        jobDao: mockJobDao,
        candidateDao: mockCandidateDao,
        applicationDao: mockApplicationDao,
      );
      await repo.init();
      final expectedJobs = sampleJobs.where((job) => job.isBookmarked).toList();
      when(mockJobDao.findBookmarkedJobs()).thenAnswer(
        (_) async => expectedJobs
            .map(
              (job) => DbJobData(
                id: job.id!,
                title: job.title,
                company: job.company,
                location: job.location,
                description: job.description,
                salary: job.salary,
                isBookmarked: job.isBookmarked,
                appliedAt: job.appliedAt?.toIso8601String(),
              ),
            )
            .toList(),
      );
      // Act
      final result = await repo.findBookmarkedJobs();
      // Assert
      verify(mockJobDao.findBookmarkedJobs()).called(1);
      expect(result, equals(expectedJobs));
    });

    test('can watchSavedCandidates', () async {
      // Arrange
      final repo = HeadhunterRepository(
        database: mockDb,
        jobDao: mockJobDao,
        candidateDao: mockCandidateDao,
        applicationDao: mockApplicationDao,
      );
      await repo.init();
      when(mockCandidateDao.watchSavedCandidates()).thenAnswer(
        (_) => Stream.value(
          sampleCandidates
              .map(
                (candidate) => DbCandidateData(
                  id: int.parse(candidate.id),
                  name: candidate.getFullName(),
                  email: '${candidate.id}@headhunter.local',
                  position: candidate.headline,
                  skills: candidate.skills.join(', '),
                  isSaved: true,
                ),
              )
              .toList(),
        ),
      );
      // Act
      final result = await repo.watchSavedCandidates().first;
      // Assert
      verify(mockCandidateDao.watchSavedCandidates()).called(1);
      expect(result, equals(sampleCandidates));
    });

    test('can watchAllApplications', () async {
      // Arrange
      final repo = HeadhunterRepository(
        database: mockDb,
        jobDao: mockJobDao,
        candidateDao: mockCandidateDao,
        applicationDao: mockApplicationDao,
      );
      await repo.init();
      when(mockApplicationDao.watchAllApplications()).thenAnswer(
        (_) => Stream.value(
          sampleApplications
              .map(
                (application) => DbApplicationData(
                  id: application.id!,
                  jobId: application.jobId,
                  jobTitle: application.jobTitle,
                  company: application.company,
                  status: application.status,
                  appliedAt: application.appliedAt!.toIso8601String(),
                ),
              )
              .toList(),
        ),
      );
      // Act
      final result = await repo.watchAllApplications().first;
      // Assert
      verify(mockApplicationDao.watchAllApplications()).called(1);
      expect(result, equals(sampleApplications));
    });
  });
}
