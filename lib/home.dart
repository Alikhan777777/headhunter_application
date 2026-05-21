import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'constants.dart';
import 'screens/screens.dart';
import 'models/models.dart';
import 'services/services.dart';
import 'providers.dart';
import 'utils/job_search.dart';

class Home extends ConsumerStatefulWidget {
  const Home({
    super.key,
    required this.recruiterMode,
    required this.applicationManager,
    required this.favoritesManager,
    required this.changeTheme,
    required this.changeColor,
    required this.colorSelected,
    required this.openedUri,
    required this.tab,
  });

  final bool recruiterMode;
  final ApplicationManager applicationManager;
  final FavoritesManager favoritesManager;
  final ValueChanged<bool> changeTheme;
  final ValueChanged<int> changeColor;
  final ColorSelection colorSelected;
  final String openedUri;
  final int tab;

  @override
  ConsumerState<Home> createState() => _HomeState();
}

class _HomeState extends ConsumerState<Home> {
  late int _selectedTab;
  String? _selectedCategory;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  List<String> _searchHistory = [];
  bool _showHistory = false;
  final FocusNode _searchFocus = FocusNode();

  int _recruiterTabFromRoute(int tab) {
    if (tab == HeadHunterTab.account.index || tab > HeadHunterTab.maxIndex) {
      return RecruiterTab.account.index;
    }
    if (tab == HeadHunterTab.chat.index) {
      return RecruiterTab.chat.index;
    }
    return tab.clamp(0, RecruiterTab.maxIndex);
  }

  void _ensureCorrectShellRoute(bool isRecruiter) {
    final path = GoRouterState.of(context).uri.path;
    if (isRecruiter && !path.startsWith('/recruiter')) {
      final target = _recruiterTabFromRoute(_selectedTab);
      context.go('/recruiter/$target');
    } else if (!isRecruiter && path.startsWith('/recruiter')) {
      context.go('/$_selectedTab');
    }
  }

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.recruiterMode
        ? widget.tab.clamp(0, RecruiterTab.maxIndex)
        : widget.tab;
    _loadSearchHistory();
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

  Future<void> _loadSearchHistory() async {
    final history = await PersistenceService.loadSearchHistory();
    if (mounted) setState(() => _searchHistory = history);
  }

  Future<void> _onSearchSubmitted(String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    await PersistenceService.addSearchHistory(trimmed);
    await _loadSearchHistory();
    _searchFocus.unfocus();
    setState(() {
      _searchQuery = trimmed;
      _showHistory = false;
    });
  }

  Future<void> _applyHistoryItem(String item) async {
    _searchController.text = item;
    _searchController.selection =
        TextSelection.collapsed(offset: item.length);
    setState(() {
      _searchQuery = item;
      _showHistory = false;
    });
    _searchFocus.unfocus();
    await PersistenceService.addSearchHistory(item);
    await _loadSearchHistory();
  }

  Future<void> _removeHistoryItem(String item) async {
    await PersistenceService.removeSearchHistoryItem(item);
    await _loadSearchHistory();
  }

  Future<void> _clearHistory() async {
    await PersistenceService.clearSearchHistory();
    await _loadSearchHistory();
  }

  List<MapEntry<Company, JobPosition>> _filteredJobs() {
    return filterJobs(
      companies: companies,
      selectedCategory: _selectedCategory,
      searchQuery: _searchQuery,
    );
  }

  @override
  void didUpdateWidget(covariant Home oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tab != widget.tab) {
      final isRecruiter = ref.read(userDaoProvider).isRecruiter;
      _selectedTab =
          isRecruiter ? _recruiterTabFromRoute(widget.tab) : widget.tab;
    }
  }

  // ─── Jobs tab (employees only) ─────────────────────────────────────────
  Widget _buildJobsTab() {
    final jobs = _filteredJobs();
    final industries = companies.map((c) => c.industry).toSet().toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedCategory == null
              ? 'All Jobs (${jobs.length})'
              : 'Jobs: $_selectedCategory (${jobs.length})',
        ),
        actions: [
          if (_selectedCategory != null)
            TextButton(
              onPressed: () => setState(() => _selectedCategory = null),
              child: const Text('Clear'),
            ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // ── Search bar ────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocus,
                  decoration: InputDecoration(
                    hintText: 'Search jobs, companies, keywords',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                                _showHistory = _searchFocus.hasFocus;
                              });
                            },
                            icon: const Icon(Icons.clear),
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) =>
                      setState(() => _searchQuery = value),
                  onSubmitted: _onSearchSubmitted,
                  textInputAction: TextInputAction.search,
                ),
              ),

              // ── Industry filter chips ─────────────────────────────────
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: industries.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final ind = industries[i];
                    final selected = _selectedCategory == ind;
                    return FilterChip(
                      label: Text(ind),
                      selected: selected,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _selectedCategory = selected ? null : ind;
                        });
                      },
                      showCheckmark: false,
                      avatar: selected
                          ? null
                          : const Icon(Icons.filter_list, size: 16),
                    );
                  },
                ),
              ),
              const SizedBox(height: 4),

              // ── Jobs list ─────────────────────────────────────────────
              Expanded(
                child: jobs.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off,
                                size: 56, color: Colors.grey[400]),
                            const SizedBox(height: 12),
                            const Text(
                                'No jobs match your current filters'),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: jobs.length,
                        itemBuilder: (context, index) {
                          final job = jobs[index].value;
                          final company = jobs[index].key;
                          return Dismissible(
                            key: ValueKey(
                                'job-${company.id}-${job.name}'),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (_) async {
                              HapticFeedback.mediumImpact();
                              return await _confirmRemoveJob(
                                  context, job.name);
                            },
                            onDismissed: (_) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content:
                                      Text('"${job.name}" dismissed'),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            background: Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.red[400],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.delete_outline,
                                      color: Colors.white, size: 28),
                                  SizedBox(height: 4),
                                  Text(
                                    'Remove',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            child: Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              child: ListTile(
                                leading: Hero(
                                  tag:
                                      'company-icon-${company.id}-${job.name}',
                                  child: CircleAvatar(
                                    backgroundColor: Theme.of(context)
                                        .colorScheme
                                        .primaryContainer,
                                    child: Text(
                                      company.name[0],
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onPrimaryContainer,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                title: Text(job.name),
                                subtitle: Text(
                                    '${company.name} • ${job.salaryRange}'),
                                trailing:
                                    const Icon(Icons.chevron_right),
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  context.go(
                                      '/${HeadHunterTab.home.value}/company/${company.id}');
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),

          // ── Search history overlay ────────────────────────────────────
          if (_showHistory && _searchHistory.isNotEmpty)
            Positioned(
              top: 68,
              left: 16,
              right: 16,
              child: _SearchHistoryDropdown(
                history: _searchHistory,
                onTap: _applyHistoryItem,
                onRemove: _removeHistoryItem,
                onClearAll: _clearHistory,
              ),
            ),
        ],
      ),
    );
  }

  Future<bool?> _confirmRemoveJob(
      BuildContext context, String jobName) async {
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
            const Icon(Icons.work_off_outlined,
                size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text(
              'Remove Job?',
              style: Theme.of(ctx)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Remove "$jobName" from your view?',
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
                    style:
                        FilledButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Remove'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecruiterBody() {
    return [
      RecruiterExplorePage(
        favoritesManager: widget.favoritesManager,
      ),
      const RecruiterChatPage(),
      AccountPage(
        useLightMode: Theme.of(context).brightness == Brightness.light,
        colorSelected: widget.colorSelected,
        onThemeChanged: widget.changeTheme,
        onColorChanged: widget.changeColor,
      ),
    ][_selectedTab.clamp(0, RecruiterTab.maxIndex)];
  }

  Widget _buildEmployeeBody() {
    return [
      ExplorePage(
        onCompanyTap: (companyId) {
          context.go('/${HeadHunterTab.home.value}/company/$companyId');
        },
        onCategoryTap: (category) {
          setState(() {
            _selectedCategory = category;
            _selectedTab = HeadHunterTab.jobs.index;
          });
          context.go('/${HeadHunterTab.jobs.value}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Filtered jobs by: $category')),
          );
        },
      ),
      _buildJobsTab(),
      const EmployeeChatPage(),
      MyOrdersPage(
        applicationManager: widget.applicationManager,
      ),
      AccountPage(
        useLightMode: Theme.of(context).brightness == Brightness.light,
        colorSelected: widget.colorSelected,
        onThemeChanged: widget.changeTheme,
        onColorChanged: widget.changeColor,
      ),
    ][_selectedTab.clamp(0, HeadHunterTab.maxIndex)];
  }

  void _onRecruiterTabSelected(int index) {
    HapticFeedback.selectionClick();
    setState(() => _selectedTab = index);
    context.go('/recruiter/$index');
  }

  void _onEmployeeTabSelected(int index) {
    HapticFeedback.selectionClick();
    setState(() => _selectedTab = index);
    context.go('/$index');
  }

  @override
  Widget build(BuildContext context) {
    final userDao = ref.watch(userDaoProvider);
    final isRecruiter = userDao.isRecruiter;

    if (!userDao.isProfileLoaded) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (userDao.role() == null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.warning_amber_rounded, size: 48),
                const SizedBox(height: 16),
                Text(
                  'Your account has no role set.',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () async {
                    await userDao.logout();
                    if (context.mounted) context.go('/login');
                  },
                  child: const Text('Back to sign in'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (isRecruiter) {
      final recruiterTab = _selectedTab.clamp(0, RecruiterTab.maxIndex);
      if (_selectedTab != recruiterTab) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _selectedTab = recruiterTab);
        });
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ensureCorrectShellRoute(true);
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ensureCorrectShellRoute(false);
      });
    }

    final currentBody =
        isRecruiter ? _buildRecruiterBody() : _buildEmployeeBody();

    return Scaffold(
      body: Column(
        children: [
          Material(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: const SizedBox(width: double.infinity),
          ),
          Expanded(child: currentBody),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab.clamp(
          0,
          isRecruiter ? RecruiterTab.maxIndex : HeadHunterTab.maxIndex,
        ),
        onDestinationSelected:
            isRecruiter ? _onRecruiterTabSelected : _onEmployeeTabSelected,
        destinations: isRecruiter
            ? const [
                NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore),
                  label: 'Explore',
                ),
                NavigationDestination(
                  icon: Icon(Icons.chat_bubble_outline),
                  selectedIcon: Icon(Icons.chat_bubble),
                  label: 'Chat',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Account',
                ),
              ]
            : [
                const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Explore',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.work_outline),
                  selectedIcon: Icon(Icons.work),
                  label: 'Jobs',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.chat_bubble_outline),
                  selectedIcon: Icon(Icons.chat_bubble),
                  label: 'Chat',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: widget.applicationManager.appliedJobIds
                        .where(
                            (id) => !widget.applicationManager.hasMeeting(id))
                        .isNotEmpty,
                    label: Text(
                      '${widget.applicationManager.appliedJobIds.where((id) => !widget.applicationManager.hasMeeting(id)).length}',
                    ),
                    child: const Icon(Icons.assignment_outlined),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: widget.applicationManager.appliedJobIds
                        .where(
                            (id) => !widget.applicationManager.hasMeeting(id))
                        .isNotEmpty,
                    label: Text(
                      '${widget.applicationManager.appliedJobIds.where((id) => !widget.applicationManager.hasMeeting(id)).length}',
                    ),
                    child: const Icon(Icons.assignment),
                  ),
                  label: 'Appointments',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Account',
                ),
              ],
      ),
    );
  }
}

// ─── Search history dropdown ─────────────────────────────────────────────────

class _SearchHistoryDropdown extends StatelessWidget {
  const _SearchHistoryDropdown({
    required this.history,
    required this.onTap,
    required this.onRemove,
    required this.onClearAll,
  });

  final List<String> history;
  final ValueChanged<String> onTap;
  final ValueChanged<String> onRemove;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(12),
      color: colorScheme.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Icon(Icons.history,
                    size: 18, color: colorScheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Text(
                  'Recent Searches',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onClearAll,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Clear all'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Items (max 6 shown)
          ...history.take(6).map((item) {
            return InkWell(
              onTap: () => onTap(item),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Icon(Icons.access_time,
                        size: 16, color: colorScheme.onSurfaceVariant),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    IconButton(
                      onPressed: () => onRemove(item),
                      icon: Icon(Icons.close,
                          size: 16,
                          color: colorScheme.onSurfaceVariant),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      tooltip: 'Remove from history',
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
