import 'package:drift/drift.dart';

import '../../models/models.dart';
import 'connection/connection.dart' as conn;

part 'headhunter_db.g.dart';

class DbJob extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get company => text()();
  TextColumn get location => text()();
  TextColumn get description => text()();
  TextColumn get salary => text()();
  BoolColumn get isBookmarked => boolean()();
  TextColumn get appliedAt => text().nullable()();
}

class DbCandidate extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get email => text()();
  TextColumn get position => text()();
  TextColumn get skills => text()(); // comma-separated
  BoolColumn get isSaved => boolean()();
}

class DbApplication extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get jobId => integer()();
  TextColumn get jobTitle => text()();
  TextColumn get company => text()();
  TextColumn get status => text()();
  TextColumn get appliedAt => text()();
}

@DriftDatabase(
  tables: [DbJob, DbCandidate, DbApplication],
  daos: [JobDao, CandidateDao, ApplicationDao],
)
class HeadhunterDatabase extends _$HeadhunterDatabase {
  HeadhunterDatabase() : super(conn.connect());

  @override
  int get schemaVersion => 1;
}

@DriftAccessor(tables: [DbJob])
class JobDao extends DatabaseAccessor<HeadhunterDatabase> with _$JobDaoMixin {
  JobDao(super.db);

  Future<List<DbJobData>> findAllJobs() => select(dbJob).get();

  Stream<List<DbJobData>> watchAllJobs() => select(dbJob).watch();

  Future<List<DbJobData>> findBookmarkedJobs() {
    return (select(dbJob)..where((tbl) => tbl.isBookmarked.equals(true))).get();
  }

  Future<int> insertJob(Insertable<DbJobData> job) => into(dbJob).insert(job);

  Future<void> updateJob(DbJobCompanion job) => update(dbJob).replace(job);

  Future<void> deleteJob(int id) =>
      (delete(dbJob)..where((t) => t.id.equals(id))).go();
}

@DriftAccessor(tables: [DbCandidate])
class CandidateDao extends DatabaseAccessor<HeadhunterDatabase>
    with _$CandidateDaoMixin {
  CandidateDao(super.db);

  Future<List<DbCandidateData>> findAllCandidates() =>
      select(dbCandidate).get();

  Stream<List<DbCandidateData>> watchSavedCandidates() {
    return (select(dbCandidate)..where((t) => t.isSaved.equals(true))).watch();
  }

  Future<int> insertCandidate(Insertable<DbCandidateData> candidate) =>
      into(dbCandidate).insert(candidate);

  Future<void> deleteCandidate(int id) =>
      (delete(dbCandidate)..where((t) => t.id.equals(id))).go();
}

@DriftAccessor(tables: [DbApplication])
class ApplicationDao extends DatabaseAccessor<HeadhunterDatabase>
    with _$ApplicationDaoMixin {
  ApplicationDao(super.db);

  Future<List<DbApplicationData>> findAllApplications() =>
      select(dbApplication).get();

  Stream<List<DbApplicationData>> watchAllApplications() =>
      select(dbApplication).watch();

  Future<int> insertApplication(Insertable<DbApplicationData> application) =>
      into(dbApplication).insert(application);

  Future<void> deleteApplication(int id) =>
      (delete(dbApplication)..where((t) => t.id.equals(id))).go();

  Future<void> updateStatus(int id, String status) {
    return (update(dbApplication)..where((t) => t.id.equals(id))).write(
      DbApplicationCompanion(status: Value(status)),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Conversion helpers (app ↔︎ db)
// NOTE: The existing app already has a `Candidate` model in `lib/models/post.dart`.
// Drift candidates use an auto-increment int ID; we store that as string in
// `Candidate.id` to keep the UI unchanged.

class Job {
  const Job({
    this.id,
    this.title = '',
    this.company = '',
    this.location = '',
    this.description = '',
    this.salary = '',
    this.isBookmarked = false,
    this.appliedAt,
  });

  final int? id;
  final String title;
  final String company;
  final String location;
  final String description;
  final String salary;
  final bool isBookmarked;
  final DateTime? appliedAt;

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'] as int?,
      title: (json['title'] ?? '') as String,
      company: (json['company'] ?? '') as String,
      location: (json['location'] ?? '') as String,
      description: (json['description'] ?? '') as String,
      salary: (json['salary'] ?? '') as String,
      isBookmarked:
          (json['is_bookmarked'] ?? json['isBookmarked'] ?? false) as bool,
      appliedAt: json['applied_at'] == null && json['appliedAt'] == null
          ? null
          : DateTime.parse((json['applied_at'] ?? json['appliedAt']) as String),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Job &&
        other.id == id &&
        other.title == title &&
        other.company == company &&
        other.location == location &&
        other.description == description &&
        other.salary == salary &&
        other.isBookmarked == isBookmarked &&
        other.appliedAt == appliedAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        title,
        company,
        location,
        description,
        salary,
        isBookmarked,
        appliedAt,
      );
}

class Application {
  const Application({
    this.id,
    this.jobId = 0,
    this.jobTitle = '',
    this.company = '',
    this.status = '',
    this.appliedAt,
  });

  final int? id;
  final int jobId;
  final String jobTitle;
  final String company;
  final String status;
  final DateTime? appliedAt;

  factory Application.fromJson(Map<String, dynamic> json) {
    return Application(
      id: json['id'] as int?,
      jobId: (json['job_id'] ?? json['jobId'] ?? 0) as int,
      jobTitle: (json['job_title'] ?? json['jobTitle'] ?? '') as String,
      company: (json['company'] ?? '') as String,
      status: (json['status'] ?? '') as String,
      appliedAt: json['applied_at'] == null && json['appliedAt'] == null
          ? null
          : DateTime.parse((json['applied_at'] ?? json['appliedAt']) as String),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Application &&
        other.id == id &&
        other.jobId == jobId &&
        other.jobTitle == jobTitle &&
        other.company == company &&
        other.status == status &&
        other.appliedAt == appliedAt;
  }

  @override
  int get hashCode => Object.hash(id, jobId, jobTitle, company, status, appliedAt);
}

Job dbJobToJob(DbJobData row) {
  return Job(
    id: row.id,
    title: row.title,
    company: row.company,
    location: row.location,
    description: row.description,
    salary: row.salary,
    isBookmarked: row.isBookmarked,
    appliedAt: row.appliedAt == null ? null : DateTime.tryParse(row.appliedAt!),
  );
}

Insertable<DbJobData> jobToInsertableDbJob(Job job) {
  return DbJobCompanion.insert(
    title: job.title,
    company: job.company,
    location: job.location,
    description: job.description,
    salary: job.salary,
    isBookmarked: job.isBookmarked,
    appliedAt: Value(job.appliedAt?.toIso8601String()),
  );
}

Candidate dbCandidateToCandidate(DbCandidateData row) {
  final parts = row.name.trim().split(RegExp(r'\s+'));
  final firstName = parts.isEmpty ? row.name : parts.first;
  final lastName = parts.length <= 1 ? '' : parts.sublist(1).join(' ');

  return Candidate(
    id: row.id.toString(),
    firstName: firstName,
    lastName: lastName,
    headline: row.position,
    bio: '',
    profileImageUrl: 'assets/profile_pics/profile_1.png',
    skills: row.skills
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(),
    yearsExperience: 0,
    matchScore: 0,
  );
}

DbCandidateCompanion candidateToInsertableDbCandidate(Candidate candidate) {
  return DbCandidateCompanion.insert(
    name: candidate.getFullName(),
    email: '${candidate.id}@headhunter.local',
    position: candidate.headline,
    skills: candidate.skills.join(', '),
    isSaved: true,
  );
}

Application dbApplicationToApplication(DbApplicationData row) {
  return Application(
    id: row.id,
    jobId: row.jobId,
    jobTitle: row.jobTitle,
    company: row.company,
    status: row.status,
    appliedAt: DateTime.parse(row.appliedAt),
  );
}

DbApplicationCompanion applicationToInsertableDbApplication(
  Application application,
) {
  return DbApplicationCompanion.insert(
    jobId: application.jobId,
    jobTitle: application.jobTitle,
    company: application.company,
    status: application.status,
    appliedAt: application.appliedAt?.toIso8601String() ?? '',
  );
}
