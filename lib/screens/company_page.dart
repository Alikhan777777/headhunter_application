import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../providers.dart';
import '../utils/appointment_picker.dart';
import '../models/user_role.dart';
import '../utils/user_picker_sheet.dart';

class CompanyPage extends StatefulWidget {
  const CompanyPage({
    super.key,
    required this.company,
    required this.applicationManager,
  });

  final Company company;
  final ApplicationManager applicationManager;

  @override
  State<CompanyPage> createState() => _CompanyPageState();
}

class _CompanyPageState extends State<CompanyPage>
    with TickerProviderStateMixin {
  // Per-job glow animation controllers  (jobName → controller)
  final Map<String, AnimationController> _glowControllers = {};
  final Map<String, Animation<double>> _glowAnims = {};

  @override
  void initState() {
    super.initState();
    for (final job in widget.company.jobs) {
      final ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1400),
      )..repeat(reverse: true);
      _glowControllers[job.name] = ctrl;
      _glowAnims[job.name] = CurvedAnimation(
        parent: ctrl,
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    for (final c in _glowControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _recordApplication(String jobTitle) async {
    widget.applicationManager.applyToJob(jobTitle);
    try {
      await ProviderScope.containerOf(context)
          .read(headhunterRepositoryProvider.notifier)
          .ensureApplication(
            jobTitle: jobTitle,
            company: widget.company.name,
          );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved locally; database sync failed: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  /// Books or updates an interview appointment at an exact date & time.
  Future<void> _bookAppointment(
    BuildContext ctx,
    String jobId, {
    required bool alsoApply,
  }) async {
    final meeting = await pickAppointmentDateTime(ctx);
    if (meeting == null || !ctx.mounted) return;

    if (alsoApply || !widget.applicationManager.hasApplied(jobId)) {
      await _recordApplication(jobId);
    }
    widget.applicationManager.scheduleMeeting(jobId, meeting);
    HapticFeedback.mediumImpact();
    setState(() {});

    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: Text('Appointment set for ${_fmt(meeting)}'),
        backgroundColor: Colors.green[700],
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _fmt(DateTime dt) {
    final months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour < 12 ? 'AM' : 'PM';
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}  $h:$m $ampm';
  }

  IconData _industryIcon(String industry) {
    final n = industry.toLowerCase();
    if (n.contains('data') || n.contains('ai')) return Icons.psychology;
    if (n.contains('cloud') || n.contains('devops')) return Icons.cloud;
    return Icons.business_center;
  }

  // ── job card ──────────────────────────────────────────────────────────────
  Widget _buildJobCard(BuildContext context, JobPosition job) {
    final hasApplied = widget.applicationManager.hasApplied(job.name);
    final meeting = widget.applicationManager.getMeeting(job.name);
    final glowAnim = _glowAnims[job.name]!;
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: glowAnim,
      builder: (ctx, child) {
        // Glow is only visible when applied & no meeting yet
        final showGlow = hasApplied && meeting == null;
        final glowOpacity = showGlow ? (0.3 + 0.5 * glowAnim.value) : 0.0;

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              if (glowOpacity > 0)
                BoxShadow(
                  color: colorScheme.primary.withOpacity(glowOpacity),
                  blurRadius: 18,
                  spreadRadius: 2,
                ),
            ],
          ),
          child: child,
        );
      },
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // job role image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.asset(
                job.imageUrl,
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              // ── title row ────────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: Text(
                      job.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _ApplyButton(
                    hasApplied: hasApplied,
                    hasAppointment: meeting != null,
                    onBookAppointment: () => _bookAppointment(
                      context,
                      job.name,
                      alsoApply: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                job.salaryRange,
                style: TextStyle(color: colorScheme.secondary),
              ),
              const SizedBox(height: 10),
              Consumer(
                builder: (context, ref, _) {
                  return SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => showUserPickerAndChat(
                        context,
                        ref,
                        role: UserRole.recruiter,
                        title: 'Message a recruiter',
                        emptyMessage:
                            'No recruiters registered yet.\n'
                            'Sign up a second account as Recruiter to test chat.',
                      ),
                      icon: const Icon(Icons.support_agent_outlined),
                      label: const Text('Contact Recruiter'),
                    ),
                  );
                },
              ),

              // ── schedule meeting button (visible once applied) ───────────
              if (hasApplied) ...[
                const SizedBox(height: 12),
                if (meeting != null) ...[
                  // Meeting badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today,
                            size: 16,
                            color: colorScheme.onPrimaryContainer),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Appointment: ${_fmt(meeting)}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Reschedule',
                          icon: Icon(Icons.edit_calendar,
                              size: 20,
                              color: colorScheme.onPrimaryContainer),
                          onPressed: () => _bookAppointment(
                            context,
                            job.name,
                            alsoApply: false,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Clear appointment',
                          icon: Icon(Icons.event_busy_outlined,
                              size: 20,
                              color: colorScheme.onPrimaryContainer),
                          onPressed: () {
                            widget.applicationManager.cancelMeeting(job.name);
                            setState(() {});
                          },
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  // Glowing "Schedule Interview" button
                  _GlowingScheduleButton(
                    onTap: () => _bookAppointment(
                      context,
                      job.name,
                      alsoApply: false,
                    ),
                  ),
                ],
              ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Hero(
                    tag: 'company-icon-${widget.company.id}',
                    child: CircleAvatar(
                      radius: 42,
                      backgroundColor: Colors.white.withOpacity(0.15),
                      child: Icon(
                        _industryIcon(widget.company.industry),
                        size: 46,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.company.name,
                    style:
                    Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.location_on, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(widget.company.address)),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.business, size: 18),
                    const SizedBox(width: 8),
                    Text(widget.company.industry),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    const Icon(Icons.star, size: 18, color: Colors.amber),
                    const SizedBox(width: 8),
                    Text(
                      '${widget.company.rating.toStringAsFixed(1)} ★',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 16),
                    Chip(
                      label: Text('${widget.company.jobs.length} Open Jobs'),
                      backgroundColor: Colors.green[100],
                    ),
                  ]),
                  const SizedBox(height: 24),
                  Text(
                    'Open Positions',
                    style:
                    Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...widget.company.jobs
                      .map((job) => _buildJobCard(context, job)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Apply pill button with fade+scale transition ──────────────────────────
class _ApplyButton extends StatelessWidget {
  const _ApplyButton({
    required this.hasApplied,
    required this.hasAppointment,
    required this.onBookAppointment,
  });
  final bool hasApplied;
  final bool hasAppointment;
  final VoidCallback onBookAppointment;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(20);
    final label = !hasApplied
        ? 'Book appointment'
        : (hasAppointment ? 'Booked ✓' : 'Applied');
    final bg = !hasApplied
        ? Colors.blue[100]
        : (hasAppointment ? Colors.green[100] : Colors.amber[50]);
    final fg = !hasApplied
        ? Colors.blue[800]
        : (hasAppointment ? Colors.green[800] : Colors.amber[900]);
    final key = '$hasApplied-$hasAppointment';

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.85, end: 1.0).animate(anim),
          child: child,
        ),
      ),
      child: Material(
        key: ValueKey<String>(key),
        color: bg,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: !hasApplied ? onBookAppointment : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Glowing "Schedule Interview" button ────────────────────────────────────
class _GlowingScheduleButton extends StatefulWidget {
  const _GlowingScheduleButton({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_GlowingScheduleButton> createState() =>
      _GlowingScheduleButtonState();
}

class _GlowingScheduleButtonState extends State<_GlowingScheduleButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  late final Animation<double> _glow =
  CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _glow,
      builder: (ctx, child) {
        final glowRadius = 6.0 + 14.0 * _glow.value;
        final glowOpacity = 0.35 + 0.45 * _glow.value;
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: colorScheme.primary.withOpacity(glowOpacity),
                blurRadius: glowRadius,
                spreadRadius: 1,
              ),
            ],
          ),
          child: child,
        );
      },
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: widget.onTap,
          icon: const Icon(Icons.calendar_month, size: 18),
          label: const Text('Pick date & time'),
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ),
    );
  }
}