import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_dao.dart';
import '../models/user_role.dart';
import '../providers.dart';
import '../screens/chat_screen.dart';

/// Opens (or creates) a 1:1 chat with another Firebase user.
Future<void> openChatWithUser(
  BuildContext context,
  WidgetRef ref, {
  required String otherUserId,
  required String otherDisplayName,
  required UserRole otherRole,
}) async {
  final userDao = ref.read(userDaoProvider);
  final myUid = userDao.userId();
  final myRole = userDao.role();
  if (myUid == null || myRole == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please sign in to message'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    return;
  }

  if (otherUserId == myUid) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('You cannot message yourself'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    return;
  }

  HapticFeedback.lightImpact();

  final chatRoomId = ChatDao.generateChatRoomId(myUid, otherUserId);
  final chatDao = ChatDao(userDao, chatRoomId);

  try {
    await chatDao.ensureChatRoom(
      otherUserId: otherUserId,
      otherDisplayName: otherDisplayName,
      otherRole: otherRole,
    );
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Could not open chat: $e'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    return;
  }

  if (!context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ChatScreen(
        chatRoomId: chatRoomId,
        otherUserId: otherUserId,
        recipientName: otherDisplayName,
      ),
    ),
  );
}
