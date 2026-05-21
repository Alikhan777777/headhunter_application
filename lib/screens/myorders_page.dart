import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../components/swipe_to_delete.dart';
import '../models/job_appointment.dart';
import '../models/models.dart';
import '../providers.dart';
import '../utils/appointment_picker.dart';

class MyOrdersPage extends ConsumerStatefulWidget {
  const MyOrdersPage({
    super.key,
    required this.applicationManager,
  });

  final ApplicationManager applicationManager;

  @override
  ConsumerState<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends ConsumerState<MyOrdersPage> {
  String _fmtDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour < 12 ? 'AM' : 'PM';
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}  $h:$m $ampm';
  }

  String _countdown(DateTime meeting) {
    final now = DateTime.now();
    final diff = meeting.difference(now);
    if (diff.isNegative) return 'Past';
    if (diff.inDays == 0) return 'Today!';
    if (diff.inDays == 1) return 'Tomorrow';
    return 'In ${diff.inDays} days';
  }

  String? _companyForJob(String jobTitle) {
    for (final company in companies) {
      if (company.jobs.any((job) => job.name == jobTitle)) {
        return company.name;
      }
    }
    return null;
  }

  Future<bool> _confirmWithdraw(String jobTitle) async {
    HapticFeedback.mediumImpact();
    return await showModalBottomSheet<bool>(
          context: context,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (ctx) => Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                const Icon(Icons.assignment_late_outlined,
                    size: 48, color: Colors.red),
                const SizedBox(height: 12),
                Text(
                  'Remove appointment?',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Remove "$jobTitle" from your appointments?',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Keep It'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Withdraw'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ) ??
        false;
  }

  Future<void> _onWithdrawn(String jobTitle) async {
    widget.applicationManager.removeApplication(jobTitle);
    await ref
        .read(headhunterRepositoryProvider.notifier)
        .deleteApplicationByJobTitle(jobTitle);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Appointment for "$jobTitle" removed'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _reschedule(String jobTitle) async {
    final meeting = await pickAppointmentDateTime(context);
    if (meeting == null || !mounted) return;
    widget.applicationManager.scheduleMeeting(jobTitle, meeting);
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Rescheduled to ${_fmtDate(meeting)}'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<JobAppointment>>(
      stream: widget.applicationManager.watchJobAppointments(),
      initialData: widget.applicationManager.appliedJobIds
          .map(
            (id) => JobAppointment(
              jobId: id,
              scheduledAt: widget.applicationManager.getMeeting(id),
            ),
          )
          .toList(),
      builder: (context, snapshot) {
        final appointments = snapshot.data ?? const <JobAppointment>[];
        final pending =
            appointments.where((a) => a.scheduledAt == null).length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('My Appointments'),
            actions: [
              if (pending > 0)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Chip(
                    label: Text('$pending need time'),
                    avatar: const Icon(Icons.hourglass_empty, size: 16),
                    backgroundColor:
                        Theme.of(context).colorScheme.tertiaryContainer,
                  ),
                ),
            ],
          ),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: appointments.isEmpty
                ? Center(
                    key: const ValueKey('orders-empty'),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_available,
                            size: 72, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        Text(
                          'No appointments yet',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Open a company, tap Book appointment,\n'
                          'and pick a date & time',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    key: ValueKey('orders-list-${appointments.length}'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    itemCount: appointments.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Swipe left on an appointment to remove it',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                        );
                      }
                      final row = appointments[index - 1];
                      final meeting = row.scheduledAt;
                      final company = _companyForJob(row.jobId);

                      return _AnimatedApplicationCard(
                        key: ValueKey('appt-${row.jobId}'),
                        index: index - 1,
                        jobTitle: row.jobId,
                        companyName: company,
                        meeting: meeting,
                        formatDate: _fmtDate,
                        countdown:
                            meeting != null ? _countdown(meeting) : null,
                        confirmWithdraw: () => _confirmWithdraw(row.jobId),
                        onWithdrawn: () => _onWithdrawn(row.jobId),
                        onReschedule: meeting != null
                            ? () => _reschedule(row.jobId)
                            : () => _reschedule(row.jobId),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}

class _AnimatedApplicationCard extends StatefulWidget {
  const _AnimatedApplicationCard({
    super.key,
    required this.index,
    required this.jobTitle,
    required this.companyName,
    required this.meeting,
    required this.formatDate,
    required this.countdown,
    required this.confirmWithdraw,
    required this.onWithdrawn,
    required this.onReschedule,
  });

  final int index;
  final String jobTitle;
  final String? companyName;
  final DateTime? meeting;
  final String Function(DateTime) formatDate;
  final String? countdown;
  final Future<bool> Function() confirmWithdraw;
  final VoidCallback onWithdrawn;
  final VoidCallback onReschedule;

  @override
  State<_AnimatedApplicationCard> createState() =>
      _AnimatedApplicationCardState();
}

class _AnimatedApplicationCardState extends State<_AnimatedApplicationCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final Animation<double> _fade =
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.18),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 60 * widget.index), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasMeeting = widget.meeting != null;
    final isUrgent = hasMeeting &&
        widget.meeting!.difference(DateTime.now()).inDays <= 1 &&
        widget.meeting!.isAfter(DateTime.now());

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: SwipeToDelete(
          dismissKey: ValueKey('dismiss-${widget.jobTitle}'),
          backgroundMargin: const EdgeInsets.only(bottom: 12),
          deleteIcon: Icons.event_busy_outlined,
          confirmDismiss: widget.confirmWithdraw,
          onDismissed: widget.onWithdrawn,
          child: Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: hasMeeting
                  ? BorderSide(
                      color: isUrgent
                          ? Colors.orange.withOpacity(0.8)
                          : colorScheme.primary.withOpacity(0.4),
                      width: 1.5,
                    )
                  : BorderSide.none,
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: hasMeeting
                        ? (isUrgent
                            ? Colors.orange[100]
                            : colorScheme.primaryContainer)
                        : Colors.green[50],
                    child: Icon(
                      hasMeeting
                          ? (isUrgent
                              ? Icons.notifications_active
                              : Icons.calendar_today)
                          : Icons.check_circle,
                      color: hasMeeting
                          ? (isUrgent
                              ? Colors.orange[800]
                              : colorScheme.primary)
                          : Colors.green[700],
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.jobTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        if (widget.companyName != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            widget.companyName!,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        if (hasMeeting) ...[
                          Text(
                            widget.formatDate(widget.meeting!),
                            style: TextStyle(
                              fontSize: 12,
                              color: isUrgent
                                  ? Colors.orange[800]
                                  : colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextButton.icon(
                            onPressed: widget.onReschedule,
                            icon: const Icon(Icons.edit_calendar, size: 16),
                            label: const Text('Change time'),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        ] else ...[
                          Text(
                            'Applied — pick a date & time on the job page',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextButton.icon(
                            onPressed: widget.onReschedule,
                            icon: const Icon(Icons.event, size: 16),
                            label: const Text('Schedule now'),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: hasMeeting
                              ? (isUrgent
                                  ? Colors.orange[100]
                                  : colorScheme.primaryContainer)
                              : Colors.green[100],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          hasMeeting ? 'Scheduled' : 'Needs time',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: hasMeeting
                                ? (isUrgent
                                    ? Colors.orange[900]
                                    : colorScheme.onPrimaryContainer)
                                : Colors.green[800],
                          ),
                        ),
                      ),
                      if (widget.countdown != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          widget.countdown!,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isUrgent
                                ? Colors.orange[800]
                                : Colors.grey[600],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
