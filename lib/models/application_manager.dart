import 'dart:async';

import 'package:flutter/widgets.dart';
import '../services/persistence_service.dart';
import 'job_appointment.dart';

/// Manages user's job applications with SharedPreferences persistence.
/// Exposes [watchJobAppointments] like Ch.14 [MemoryRepository.watchAllRecipes].
class ApplicationManager extends ChangeNotifier {
  final List<String> _appliedJobIds = [];
  final Map<String, DateTime> _scheduledMeetings = {};
  bool _loaded = false;

  final StreamController<List<JobAppointment>> _appointmentsController =
      StreamController<List<JobAppointment>>();

  late final Stream<List<JobAppointment>> _appointmentsStream;

  ApplicationManager() {
    _appointmentsStream =
        _appointmentsController.stream.asBroadcastStream(
      onListen: (subscription) {
        _appointmentsController.sink.add(_snapshotAppointments());
      },
    );
    _load();
  }

  List<JobAppointment> _snapshotAppointments() {
    final list = <JobAppointment>[];
    for (final id in _appliedJobIds) {
      list.add(JobAppointment(
        jobId: id,
        scheduledAt: _scheduledMeetings[id],
      ));
    }
    return List.unmodifiable(list);
  }

  void _emitAppointments() {
    _appointmentsController.add(_snapshotAppointments());
    notifyListeners();
  }

  /// Broadcast stream of current applications / appointments.
  Stream<List<JobAppointment>> watchJobAppointments() => _appointmentsStream;

  Future<void> _load() async {
    final ids = await PersistenceService.loadApplicationIds();
    final meetings = await PersistenceService.loadMeetings();
    _appliedJobIds.addAll(ids);
    _scheduledMeetings.addAll(meetings);
    _loaded = true;
    _emitAppointments();
  }

  bool get isLoaded => _loaded;

  List<String> get appliedJobIds => List.unmodifiable(_appliedJobIds);

  Map<String, DateTime> get scheduledMeetings =>
      Map.unmodifiable(_scheduledMeetings);

  /// Apply to a job
  void applyToJob(String jobId) {
    if (!_appliedJobIds.contains(jobId)) {
      _appliedJobIds.add(jobId);
      PersistenceService.saveApplicationIds(_appliedJobIds);
      _emitAppointments();
    }
  }

  /// Remove application
  void removeApplication(String jobId) {
    _appliedJobIds.remove(jobId);
    _scheduledMeetings.remove(jobId);
    PersistenceService.saveApplicationIds(_appliedJobIds);
    PersistenceService.saveMeetings(_scheduledMeetings);
    _emitAppointments();
  }

  /// Schedule (or reschedule) a meeting for a job
  void scheduleMeeting(String jobId, DateTime dateTime) {
    _scheduledMeetings[jobId] = dateTime;
    PersistenceService.saveMeetings(_scheduledMeetings);
    _emitAppointments();
  }

  /// Remove a scheduled meeting
  void cancelMeeting(String jobId) {
    _scheduledMeetings.remove(jobId);
    PersistenceService.saveMeetings(_scheduledMeetings);
    _emitAppointments();
  }

  /// Check if applied
  bool hasApplied(String jobId) => _appliedJobIds.contains(jobId);

  /// Check if a meeting is scheduled
  bool hasMeeting(String jobId) => _scheduledMeetings.containsKey(jobId);

  /// Get meeting for a job (nullable)
  DateTime? getMeeting(String jobId) => _scheduledMeetings[jobId];

  /// Get total applications
  int get totalApplications => _appliedJobIds.length;

  @override
  void dispose() {
    _appointmentsController.close();
    super.dispose();
  }
}
