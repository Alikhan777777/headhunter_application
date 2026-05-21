import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/favorites_manager.dart';
import '../models/models.dart';
import '../models/user_role.dart';
import '../providers.dart';
import '../services/persistence_service.dart';
import '../utils/user_picker_sheet.dart';

Future<void> showCandidateDetailSheet({
  required BuildContext context,
  required WidgetRef ref,
  required Candidate candidate,
  required FavoritesManager favoritesManager,
  VoidCallback? onUpdated,
  bool allowDelete = true,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return _CandidateDetailSheet(
        candidate: candidate,
        favoritesManager: favoritesManager,
        onUpdated: onUpdated,
        allowDelete: allowDelete,
      );
    },
  );
}

class _CandidateDetailSheet extends ConsumerStatefulWidget {
  const _CandidateDetailSheet({
    required this.candidate,
    required this.favoritesManager,
    this.onUpdated,
    required this.allowDelete,
  });

  final Candidate candidate;
  final FavoritesManager favoritesManager;
  final VoidCallback? onUpdated;
  final bool allowDelete;

  @override
  ConsumerState<_CandidateDetailSheet> createState() =>
      _CandidateDetailSheetState();
}

class _CandidateDetailSheetState extends ConsumerState<_CandidateDetailSheet> {
  late bool _isSaved;

  @override
  void initState() {
    super.initState();
    _isSaved = widget.favoritesManager.favoriteCandidateIds
        .contains(widget.candidate.id);
  }

  Future<void> _toggleSave() async {
    final repo = ref.read(headhunterRepositoryProvider.notifier);
    if (_isSaved) {
      widget.favoritesManager.removeFavorite(widget.candidate.id);
      await repo.removeCandidate(widget.candidate);
    } else {
      widget.favoritesManager.saveFavorite(widget.candidate.id);
      await repo.saveCandidate(widget.candidate);
    }
    setState(() => _isSaved = !_isSaved);
    widget.onUpdated?.call();
  }

  Future<void> _deleteCandidate() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete candidate?'),
        content: Text(
          'Remove ${widget.candidate.getFullName()} from your list? '
          'They will be hidden from search and removed from saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final repo = ref.read(headhunterRepositoryProvider.notifier);
    widget.favoritesManager.removeFavorite(widget.candidate.id);
    await repo.removeCandidate(widget.candidate);
    await PersistenceService.dismissCandidate(widget.candidate.id);

    if (!mounted) return;
    Navigator.pop(context);
    widget.onUpdated?.call();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${widget.candidate.getFullName()}" deleted'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openChat() {
    showUserPickerAndChat(
      context,
      ref,
      role: UserRole.employee,
      title: 'Message an employee',
      emptyMessage:
          'No employee accounts yet.\n'
          'Candidates in Explore are sample profiles — chat with real '
          'Employee accounts from sign-up.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final candidate = widget.candidate;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 44,
              backgroundImage: AssetImage(candidate.profileImageUrl),
            ),
            const SizedBox(height: 16),
            Text(
              candidate.getFullName(),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              candidate.headline,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              candidate.getCandidateInfo(),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            if (candidate.bio.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                candidate.bio,
                style: theme.textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 16),
            Text(
              'Skills',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: candidate.skills
                  .map((skill) => Chip(label: Text(skill)))
                  .toList(),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _openChat,
              icon: const Icon(Icons.message_outlined),
              label: const Text('Message'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _toggleSave,
              icon: Icon(
                _isSaved ? Icons.bookmark_remove : Icons.bookmark_add,
              ),
              label: Text(_isSaved ? 'Remove from Saved' : 'Save Candidate'),
            ),
            if (widget.allowDelete) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _deleteCandidate,
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
