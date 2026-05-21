/// One job application row with optional scheduled interview time (Ch.14-style model).
class JobAppointment {
  const JobAppointment({
    this.jobId = '',
    this.scheduledAt,
  });

  final String jobId;
  final DateTime? scheduledAt;

  factory JobAppointment.fromJson(Map<String, dynamic> json) {
    return JobAppointment(
      jobId: (json['job_id'] ?? json['jobId'] ?? '') as String,
      scheduledAt: json['scheduled_at'] == null && json['scheduledAt'] == null
          ? null
          : DateTime.parse(
              (json['scheduled_at'] ?? json['scheduledAt']) as String,
            ),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is JobAppointment &&
        other.jobId == jobId &&
        other.scheduledAt == scheduledAt;
  }

  @override
  int get hashCode => Object.hash(jobId, scheduledAt);
}
