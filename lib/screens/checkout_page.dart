import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../components/components.dart';
import '../components/candidate_detail_sheet.dart';
import '../components/swipe_to_delete.dart';
import '../providers.dart';
import '../services/persistence_service.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({
    super.key,
    required this.favoritesManager,
    required this.onCandidateTap,
    this.recruiterMode = false,
  });

  final FavoritesManager favoritesManager;
  final ValueChanged<String> onCandidateTap;
  final bool recruiterMode;

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  @override
  Widget build(BuildContext context) {
    final repo = ref.read(headhunterRepositoryProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Candidates'),
      ),
      body: StreamBuilder<List<Candidate>>(
        stream: repo.watchSavedCandidates(),
        builder: (context, snapshot) {
          final savedCandidates = snapshot.data ?? const <Candidate>[];

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: child,
            ),
            child: savedCandidates.isEmpty
                ? Center(
                    key: const ValueKey('saved-empty'),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.favorite_border,
                            size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          'No saved candidates',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    key: ValueKey('saved-list-${savedCandidates.length}'),
                    itemCount: savedCandidates.length,
                    itemBuilder: (context, index) {
                      final candidate = savedCandidates[index];
                      return SwipeToDelete(
                        dismissKey: ValueKey('candidate-${candidate.id}'),
                        deleteIcon: Icons.person_remove_outlined,
                        confirmDismiss: () => confirmDeleteSheet(
                          context,
                          title: 'Remove candidate?',
                          message:
                              'Remove "${candidate.getFullName()}" from your saved candidates?',
                          confirmLabel: 'Remove',
                          icon: Icons.person_remove_outlined,
                        ),
                        onDismissed: () async {
                          repo.removeCandidate(candidate);
                          widget.favoritesManager.removeFavorite(candidate.id);
                          if (widget.recruiterMode) {
                            await PersistenceService.dismissCandidate(
                              candidate.id,
                            );
                          }
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                widget.recruiterMode
                                    ? '"${candidate.getFullName()}" deleted'
                                    : '"${candidate.getFullName()}" removed from saved',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: CandidateCard(
                          candidate: candidate,
                          onTap: () {
                            if (widget.recruiterMode) {
                              showCandidateDetailSheet(
                                context: context,
                                ref: ref,
                                candidate: candidate,
                                favoritesManager: widget.favoritesManager,
                                onUpdated: () => setState(() {}),
                                allowDelete: true,
                              );
                            } else {
                              widget.onCandidateTap(candidate.id);
                            }
                          },
                        ),
                      );
                    },
                  ),
          );
        },
      ),
    );
  }
}