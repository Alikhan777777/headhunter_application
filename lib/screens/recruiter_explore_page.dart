import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../components/employee_account_card.dart';
import '../components/employee_profile_sheet.dart';
import '../components/swipe_to_delete.dart';
import '../models/favorites_manager.dart';
import '../models/user_role.dart';
import '../providers.dart';
import '../services/persistence_service.dart';
import '../services/user_directory.dart';

enum _RecruiterExploreView { all, saved }

/// Recruiter home: browse registered employee accounts from Firestore.
class RecruiterExplorePage extends ConsumerStatefulWidget {
  const RecruiterExplorePage({
    super.key,
    required this.favoritesManager,
  });

  final FavoritesManager favoritesManager;

  @override
  ConsumerState<RecruiterExplorePage> createState() =>
      _RecruiterExplorePageState();
}

class _RecruiterExplorePageState extends ConsumerState<RecruiterExplorePage> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  final _directory = UserDirectory();

  _RecruiterExploreView _view = _RecruiterExploreView.all;
  String _searchQuery = '';
  List<String> _searchHistory = [];
  Set<String> _dismissedIds = {};
  bool _showHistory = false;

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchFocus.addListener(() {
      if (_searchFocus.hasFocus) {
        setState(() => _showHistory = true);
      } else {
        Future.delayed(const Duration(milliseconds: 150), () {
          if (mounted) setState(() => _showHistory = false);
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final history = await PersistenceService.loadCandidateSearchHistory();
    final dismissed = await PersistenceService.loadDismissedCandidateIds();
    if (mounted) {
      setState(() {
        _searchHistory = history;
        _dismissedIds = dismissed;
      });
    }
  }

  List<UserProfile> _filterEmployees(List<UserProfile> employees) {
    final query = _searchQuery.trim().toLowerCase();
    return employees.where((e) {
      if (_dismissedIds.contains(e.uid)) return false;
      if (query.isEmpty) return true;
      return e.displayName.toLowerCase().contains(query) ||
          e.email.toLowerCase().contains(query);
    }).toList();
  }

  List<UserProfile> _savedFrom(List<UserProfile> employees) {
    final saved = widget.favoritesManager.favoriteCandidateIds.toSet();
    return employees.where((e) => saved.contains(e.uid)).toList();
  }

  void _openEmployee(UserProfile profile) {
    showEmployeeProfileSheet(
      context: context,
      ref: ref,
      profile: profile,
      favoritesManager: widget.favoritesManager,
      onUpdated: () {
        _loadData();
        setState(() {});
      },
    );
  }

  Future<bool> _confirmHide(UserProfile profile) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Hide from explore?'),
            content: Text(
              'Hide ${profile.displayName} from your list? '
              'You can still message them from Chat.',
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
        ) ??
        false;
  }

  Future<void> _performHide(UserProfile profile) async {
    widget.favoritesManager.removeFavorite(profile.uid);
    await PersistenceService.dismissCandidate(profile.uid);
    await _loadData();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${profile.displayName}" hidden from explore'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<bool> _confirmUnsave(UserProfile profile) {
    return confirmDeleteSheet(
      context,
      title: 'Remove from saved?',
      message: 'Remove "${profile.displayName}" from your saved list?',
      confirmLabel: 'Remove',
      icon: Icons.bookmark_remove_outlined,
    );
  }

  void _performUnsave(UserProfile profile) {
    widget.favoritesManager.removeFavorite(profile.uid);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${profile.displayName}" removed from saved'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final myUid = ref.watch(userDaoProvider).userId();

    return Scaffold(
      body: StreamBuilder<List<UserProfile>>(
        stream: _directory.watchUsersWithRole(
          UserRole.employee,
          excludeUserId: myUid,
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final allEmployees = snapshot.data ?? const [];
          final display = _view == _RecruiterExploreView.saved
              ? _savedFrom(allEmployees)
              : _filterEmployees(allEmployees);

          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Find talent',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Browse real employee accounts registered in the app.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SegmentedButton<_RecruiterExploreView>(
                            segments: const [
                              ButtonSegment(
                                value: _RecruiterExploreView.all,
                                label: Text('All'),
                                icon: Icon(Icons.people_outline),
                              ),
                              ButtonSegment(
                                value: _RecruiterExploreView.saved,
                                label: Text('Saved'),
                                icon: Icon(Icons.bookmark_outline),
                              ),
                            ],
                            selected: {_view},
                            onSelectionChanged: (v) {
                              setState(() => _view = v.first);
                            },
                          ),
                          if (display.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              _view == _RecruiterExploreView.saved
                                  ? 'Swipe left to remove from saved'
                                  : 'Swipe left to hide from explore',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          if (_view == _RecruiterExploreView.all)
                            TextField(
                              controller: _searchController,
                              focusNode: _searchFocus,
                              decoration: InputDecoration(
                                hintText: 'Search by name or email…',
                                prefixIcon: const Icon(Icons.search),
                                suffixIcon: _searchQuery.isEmpty
                                    ? null
                                    : IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() => _searchQuery = '');
                                        },
                                      ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onChanged: (v) => setState(() => _searchQuery = v),
                              onSubmitted: (v) async {
                                if (v.trim().isEmpty) return;
                                await PersistenceService
                                    .addCandidateSearchHistory(v.trim());
                                await _loadData();
                              },
                              textInputAction: TextInputAction.search,
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (display.isEmpty)
                    SliverFillRemaining(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.person_off_outlined,
                                  size: 56, color: Colors.grey[400]),
                              const SizedBox(height: 12),
                              Text(
                                _view == _RecruiterExploreView.saved
                                    ? 'No saved employees yet'
                                    : allEmployees.isEmpty
                                        ? 'No employee accounts yet.\n'
                                          'Ask people to sign up as Employee.'
                                        : 'No employees match your search',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final employee = display[index];
                          final isSaved = widget.favoritesManager
                              .isFavorite(employee.uid);

                          if (_view == _RecruiterExploreView.saved) {
                            return SwipeToDelete(
                              dismissKey: ValueKey('saved-${employee.uid}'),
                              deleteLabel: 'Remove',
                              deleteIcon: Icons.bookmark_remove_outlined,
                              confirmDismiss: () => _confirmUnsave(employee),
                              onDismissed: () => _performUnsave(employee),
                              child: EmployeeAccountCard(
                                profile: employee,
                                isSaved: true,
                                onTap: () => _openEmployee(employee),
                              ),
                            );
                          }

                          return SwipeToDelete(
                            dismissKey: ValueKey('explore-${employee.uid}'),
                            deleteLabel: 'Hide',
                            confirmDismiss: () => _confirmHide(employee),
                            onDismissed: () => _performHide(employee),
                            child: EmployeeAccountCard(
                              profile: employee,
                              isSaved: isSaved,
                              onTap: () {
                                HapticFeedback.lightImpact();
                                _openEmployee(employee);
                              },
                            ),
                          );
                        },
                        childCount: display.length,
                      ),
                    ),
                ],
              ),
              if (_showHistory &&
                  _searchHistory.isNotEmpty &&
                  _view == _RecruiterExploreView.all)
                Positioned(
                  top: 200,
                  left: 16,
                  right: 16,
                  child: Material(
                    elevation: 8,
                    borderRadius: BorderRadius.circular(12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: _searchHistory.take(5).map((item) {
                        return ListTile(
                          dense: true,
                          leading: const Icon(Icons.history, size: 18),
                          title: Text(item),
                          onTap: () {
                            _searchController.text = item;
                            setState(() {
                              _searchQuery = item;
                              _showHistory = false;
                            });
                            _searchFocus.unfocus();
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
