import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/favorites_manager.dart';
import '../models/user_role.dart';
import '../utils/open_chat.dart';
import '../services/persistence_service.dart';

Future<void> showEmployeeProfileSheet({
  required BuildContext context,
  required WidgetRef ref,
  required UserProfile profile,
  required FavoritesManager favoritesManager,
  VoidCallback? onUpdated,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _EmployeeProfileSheet(
      profile: profile,
      favoritesManager: favoritesManager,
      onUpdated: onUpdated,
    ),
  );
}

class _EmployeeProfileSheet extends ConsumerStatefulWidget {
  const _EmployeeProfileSheet({
    required this.profile,
    required this.favoritesManager,
    this.onUpdated,
  });

  final UserProfile profile;
  final FavoritesManager favoritesManager;
  final VoidCallback? onUpdated;

  @override
  ConsumerState<_EmployeeProfileSheet> createState() =>
      _EmployeeProfileSheetState();
}

class _EmployeeProfileSheetState extends ConsumerState<_EmployeeProfileSheet> {
  late bool _isSaved;

  @override
  void initState() {
    super.initState();
    _isSaved = widget.favoritesManager.isFavorite(widget.profile.uid);
  }

  void _toggleSave() {
    if (_isSaved) {
      widget.favoritesManager.removeFavorite(widget.profile.uid);
    } else {
      widget.favoritesManager.saveFavorite(widget.profile.uid);
    }
    setState(() => _isSaved = !_isSaved);
    widget.onUpdated?.call();
  }

  Future<void> _hideFromList() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hide from explore?'),
        content: Text(
          'Remove ${widget.profile.displayName} from your explore list? '
          'You can still find them in Chat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hide'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    widget.favoritesManager.removeFavorite(widget.profile.uid);
    await PersistenceService.dismissCandidate(widget.profile.uid);
    if (!mounted) return;
    Navigator.pop(context);
    widget.onUpdated?.call();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${widget.profile.displayName}" hidden from explore'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _message() {
    Navigator.pop(context);
    openChatWithUser(
      context,
      ref,
      otherUserId: widget.profile.uid,
      otherDisplayName: widget.profile.displayName,
      otherRole: UserRole.employee,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    final theme = Theme.of(context);
    final initial = profile.displayName.isNotEmpty
        ? profile.displayName[0].toUpperCase()
        : '?';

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
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(
                initial,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              profile.displayName,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              profile.email,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Registered employee',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _message,
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Message'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _toggleSave,
              icon: Icon(_isSaved ? Icons.bookmark : Icons.bookmark_outline),
              label: Text(_isSaved ? 'Saved' : 'Save candidate'),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: _hideFromList,
              icon: const Icon(Icons.visibility_off_outlined),
              label: const Text('Hide from explore'),
              style: TextButton.styleFrom(foregroundColor: Colors.red[700]),
            ),
          ],
        ),
      ),
    );
  }
}
