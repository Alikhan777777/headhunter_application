import 'package:flutter/material.dart';

import '../models/user_role.dart';
import 'chat_inbox_page.dart';

/// Recruiter: list employee accounts and open a chat.
class RecruiterChatPage extends StatelessWidget {
  const RecruiterChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ChatInboxPage(
      oppositeRole: UserRole.employee,
      searchHint: 'Search employees by name or email…',
      emptyTitle:
          'No employees found.\nAsk people to sign up as Employee in the app.',
    );
  }
}
