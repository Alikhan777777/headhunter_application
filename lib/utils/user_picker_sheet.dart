import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_role.dart';
import '../providers.dart';
import '../services/user_directory.dart';
import 'open_chat.dart';

/// Bottom sheet to pick a user with [role] and open a chat.
Future<void> showUserPickerAndChat(
  BuildContext context,
  WidgetRef ref, {
  required UserRole role,
  required String title,
  required String emptyMessage,
}) async {
  final userDao = ref.read(userDaoProvider);
  final myUid = userDao.userId();
  if (myUid == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please sign in to message'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      final directory = UserDirectory();
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        minChildSize: 0.35,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<UserProfile>>(
                  stream: directory.watchUsersWithRole(
                    role,
                    excludeUserId: myUid,
                  ),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text(snapshot.error.toString()));
                    }

                    final users = snapshot.data ?? const [];
                    if (users.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            emptyMessage,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      controller: scrollController,
                      itemCount: users.length,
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
                          title: Text(user.displayName),
                          subtitle: Text(user.email),
                          trailing: const Icon(Icons.chat_outlined),
                          onTap: () {
                            Navigator.pop(ctx);
                            openChatWithUser(
                              context,
                              ref,
                              otherUserId: user.uid,
                              otherDisplayName: user.displayName,
                              otherRole: user.role,
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      );
    },
  );
}
