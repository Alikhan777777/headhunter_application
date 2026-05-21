import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Red background revealed when swiping a list row to the left.
class SwipeDeleteBackground extends StatelessWidget {
  const SwipeDeleteBackground({
    super.key,
    this.label = 'Remove',
    this.icon = Icons.delete_outline,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  });

  final String label;
  final IconData icon;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: Colors.red[400],
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Wraps [child] so a left swipe (endToStart) can delete after confirmation.
class SwipeToDelete extends StatelessWidget {
  const SwipeToDelete({
    super.key,
    required this.dismissKey,
    required this.child,
    required this.confirmDismiss,
    required this.onDismissed,
    this.deleteLabel = 'Remove',
    this.deleteIcon = Icons.delete_outline,
    this.backgroundMargin = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  });

  final Key dismissKey;
  final Widget child;
  final Future<bool> Function() confirmDismiss;
  final VoidCallback onDismissed;
  final String deleteLabel;
  final IconData deleteIcon;
  final EdgeInsets backgroundMargin;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: dismissKey,
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        HapticFeedback.mediumImpact();
        return confirmDismiss();
      },
      onDismissed: (_) => onDismissed(),
      background: SwipeDeleteBackground(
        label: deleteLabel,
        icon: deleteIcon,
        margin: backgroundMargin,
      ),
      child: child,
    );
  }
}

Future<bool> confirmDeleteSheet(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Remove',
  IconData icon = Icons.delete_outline,
}) {
  return showModalBottomSheet<bool>(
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
          Icon(icon, size: 48, color: Colors.red[400]),
          const SizedBox(height: 12),
          Text(
            title,
            style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(confirmLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  ).then((value) => value ?? false);
}
