import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_role.dart';
import '../providers.dart';
import '../services/user_directory.dart';
import '../utils/open_chat.dart';

/// Directory of users to chat with (single "Chats" list).
class ChatInboxPage extends ConsumerStatefulWidget {
  const ChatInboxPage({
    super.key,
    required this.oppositeRole,
    required this.searchHint,
    required this.emptyTitle,
  });

  final UserRole oppositeRole;
  final String searchHint;
  final String emptyTitle;

  @override
  ConsumerState<ChatInboxPage> createState() => _ChatInboxPageState();
}

class _ChatInboxPageState extends ConsumerState<ChatInboxPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userDao = ref.watch(userDaoProvider);
    final myUid = userDao.userId();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
      ),
      body: myUid == null
          ? const Center(child: Text('Sign in to use messages'))
          : _ChatDirectoryList(
              oppositeRole: widget.oppositeRole,
              excludeUserId: myUid,
              searchQuery: _searchQuery,
              searchHint: widget.searchHint,
              emptyTitle: widget.emptyTitle,
              searchController: _searchController,
              onSearchChanged: (v) => setState(() => _searchQuery = v),
              onOpen: (profile) => openChatWithUser(
                context,
                ref,
                otherUserId: profile.uid,
                otherDisplayName: profile.displayName,
                otherRole: profile.role,
              ),
            ),
    );
  }
}

class _ChatDirectoryList extends StatelessWidget {
  const _ChatDirectoryList({
    required this.oppositeRole,
    required this.excludeUserId,
    required this.searchQuery,
    required this.searchHint,
    required this.emptyTitle,
    required this.searchController,
    required this.onSearchChanged,
    required this.onOpen,
  });

  final UserRole oppositeRole;
  final String excludeUserId;
  final String searchQuery;
  final String searchHint;
  final String emptyTitle;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<UserProfile> onOpen;

  @override
  Widget build(BuildContext context) {
    final directory = UserDirectory();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: searchHint,
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: onSearchChanged,
          ),
        ),
        Expanded(
          child: StreamBuilder<List<UserProfile>>(
            stream: directory.watchUsersWithRole(
              oppositeRole,
              excludeUserId: excludeUserId,
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text(snapshot.error.toString()));
              }

              final query = searchQuery.trim().toLowerCase();
              final users = (snapshot.data ?? const [])
                  .where(
                    (u) =>
                        query.isEmpty ||
                        u.displayName.toLowerCase().contains(query) ||
                        u.email.toLowerCase().contains(query),
                  )
                  .toList();

              if (users.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      emptyTitle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              return ListView.separated(
                itemCount: users.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final user = users[index];
                  return ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        user.displayName.isNotEmpty
                            ? user.displayName[0].toUpperCase()
                            : '?',
                      ),
                    ),
                    title: Text(
                      user.displayName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(user.email),
                    trailing: Icon(
                      Icons.chat_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    onTap: () => onOpen(user),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
