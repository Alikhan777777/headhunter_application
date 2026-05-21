import 'package:flutter/material.dart';

import '../models/user_role.dart';
import 'chat_inbox_page.dart';

/// Employee: list recruiter accounts and open a chat.
class EmployeeChatPage extends StatelessWidget {
  const EmployeeChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ChatInboxPage(
      oppositeRole: UserRole.recruiter,
      searchHint: 'Search recruiters by name or email…',
      emptyTitle:
          'No recruiters found.\nAsk a teammate to sign up as Recruiter.',
    );
  }
}
