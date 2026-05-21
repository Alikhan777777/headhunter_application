import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/headhunter_db.dart';
import '../../models/models.dart';

class HeadhunterState {
  const HeadhunterState({
    this.jobs = const [],
    this.savedCandidates = const [],
    this.applications = const [],
  });

  final List<Job> jobs;
  final List<Candidate> savedCandidates;
  final List<Application> applications;

  HeadhunterState copyWith({
    List<Job>? jobs,
    List<Candidate>? savedCandidates,
    List<Application>? applications,
  }) {
    return HeadhunterState(
      jobs: jobs ?? this.jobs,
      savedCandidates: savedCandidates ?? this.savedCandidates,
      applications: applications ?? this.applications,
    );
  }
}

abstract class Repository {
  Future<void> init();
  Future<void> close();
}

class HeadhunterRepository extends Notifier<HeadhunterState>
    implements Repository {
  HeadhunterRepository({
    HeadhunterDatabase? database,
    JobDao? jobDao,
    CandidateDao? candidateDao,
    ApplicationDao? applicationDao,
  })  : _injectedDatabase = database,
        _injectedJobDao = jobDao,
        _injectedCandidateDao = candidateDao,
        _injectedApplicationDao = applicationDao {
    if (database != null) {
      this.database = database;
    }
  }

  final HeadhunterDatabase? _injectedDatabase;
  final JobDao? _injectedJobDao;
  final CandidateDao? _injectedCandidateDao;
  final ApplicationDao? _injectedApplicationDao;

  late HeadhunterDatabase database;
  late JobDao _jobDao;
  late CandidateDao _candidateDao;
  late ApplicationDao _applicationDao;

  Stream<List<Job>>? jobStream;
  Stream<List<Candidate>>? savedCandidateStream;
  Stream<List<Application>>? applicationStream;

  @override
  HeadhunterState build() => const HeadhunterState();

  @override
  Future<void> init() async {
    database = _injectedDatabase ?? HeadhunterDatabase();
    _jobDao = _injectedJobDao ?? JobDao(database);
    _candidateDao = _injectedCandidateDao ?? CandidateDao(database);
    _applicationDao = _injectedApplicationDao ?? ApplicationDao(database);
  }

  @override
  Future<void> close() => database.close();

  // Jobs
  Future<List<Job>> findAllJobs() async {
    final rows = await _jobDao.findAllJobs();
    return rows.map(dbJobToJob).toList();
  }

  Stream<List<Job>> watchAllJobs() {
    jobStream ??= _jobDao.watchAllJobs().map(
          (rows) => rows.map(dbJobToJob).toList(),
        );
    return jobStream!;
  }

  Future<List<Job>> findBookmarkedJobs() async {
    final rows = await _jobDao.findBookmarkedJobs();
    return rows.map(dbJobToJob).toList();
  }

  Future<int> insertJob(Job job) async {
    try {
      final id = await _jobDao.insertJob(jobToInsertableDbJob(job));
      return id;
    } catch (_) {
      rethrow;
    }
  }

  Future<void> deleteJob(Job job) async {
    final id = job.id;
    if (id == null) return;
    state = state.copyWith(jobs: state.jobs.where((j) => j.id != id).toList());
    await _jobDao.deleteJob(id);
  }

  // Candidates
  Stream<List<Candidate>> watchSavedCandidates() {
    savedCandidateStream ??= _candidateDao.watchSavedCandidates().map(
          (rows) => rows.map(dbCandidateToCandidate).toList(),
        );
    return savedCandidateStream!;
  }

  Future<void> saveCandidate(Candidate candidate) async {
    await _candidateDao.insertCandidate(candidateToInsertableDbCandidate(
      candidate,
    ));
    // Optimistic state update for quick UI feedback
    state = state.copyWith(
      savedCandidates: {...state.savedCandidates, candidate}.toList(),
    );
  }

  Future<void> removeCandidate(Candidate candidate) async {
    final id = int.tryParse(candidate.id);
    if (id == null) return;
    await _candidateDao.deleteCandidate(id);
    state = state.copyWith(
      savedCandidates: state.savedCandidates.where((c) => c.id != candidate.id).toList(),
    );
  }

  // Applications
  Stream<List<Application>> watchAllApplications() {
    applicationStream ??= _applicationDao.watchAllApplications().map(
          (rows) => rows.map(dbApplicationToApplication).toList(),
        );
    return applicationStream!;
  }

  Future<List<Application>> findAllApplications() async {
    final rows = await _applicationDao.findAllApplications();
    return rows.map(dbApplicationToApplication).toList();
  }

  Future<bool> hasApplicationForJobTitle(String jobTitle) async {
    final rows = await _applicationDao.findAllApplications();
    return rows.any((row) => row.jobTitle == jobTitle);
  }

  /// Inserts an application row if this job title is not already stored.
  Future<void> ensureApplication({
    required String jobTitle,
    required String company,
  }) async {
    if (await hasApplicationForJobTitle(jobTitle)) return;

    final app = Application(
      id: null,
      jobId: 0,
      jobTitle: jobTitle,
      company: company,
      status: 'pending',
      appliedAt: DateTime.now(),
    );
    await _applicationDao.insertApplication(
      applicationToInsertableDbApplication(app),
    );
    state = state.copyWith(applications: [...state.applications, app]);
  }

  Future<void> deleteApplicationByJobTitle(String jobTitle) async {
    final rows = await _applicationDao.findAllApplications();
    for (final row in rows) {
      if (row.jobTitle == jobTitle) {
        await _applicationDao.deleteApplication(row.id);
      }
    }
    state = state.copyWith(
      applications:
          state.applications.where((a) => a.jobTitle != jobTitle).toList(),
    );
  }

  Future<void> applyToJob(Job job) async {
    if (await hasApplicationForJobTitle(job.title)) return;

    final app = Application(
      id: null,
      jobId: job.id ?? 0,
      jobTitle: job.title,
      company: job.company,
      status: 'pending',
      appliedAt: DateTime.now(),
    );
    await _applicationDao.insertApplication(
      applicationToInsertableDbApplication(app),
    );
    state = state.copyWith(applications: [...state.applications, app]);
  }

  Future<void> updateApplicationStatus(
    Application application,
    String status,
  ) async {
    final id = application.id;
    if (id == null) return;
    await _applicationDao.updateStatus(id, status);
    state = state.copyWith(
      applications: state.applications
          .map((a) => a.id != null && a.id == id
              ? Application(
                  id: a.id,
                  jobId: a.jobId,
                  jobTitle: a.jobTitle,
                  company: a.company,
                  status: status,
                  appliedAt: a.appliedAt,
                )
              : a)
          .toList(),
    );
  }

  Future<void> deleteApplication(Application application) async {
    final id = application.id;
    if (id == null) return;
    await _applicationDao.deleteApplication(id);
    state = state.copyWith(
      applications: state.applications.where((a) => a.id != id).toList(),
    );
  }
}
