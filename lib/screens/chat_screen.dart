import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../components/chat_message_widget.dart';
import '../providers.dart';
import '../services/user_directory.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({
    super.key,
    required this.chatRoomId,
    required this.otherUserId,
    required this.recipientName,
  });

  final String chatRoomId;
  final String otherUserId;
  final String recipientName;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureRoom());
  }

  Future<void> _ensureRoom() async {
    final userDao = ref.read(userDaoProvider);
    final role = userDao.role();
    if (role == null) return;

    final directory = UserDirectory();
    final other = await directory.fetchUser(widget.otherUserId);
    if (other == null || !mounted) return;

    try {
      await ref.read(chatDaoProvider(widget.chatRoomId)).ensureChatRoom(
            otherUserId: other.uid,
            otherDisplayName: other.displayName,
            otherRole: other.role,
          );
    } catch (_) {
      // Room metadata is best-effort; sending still works if rules allow.
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    try {
      final chatDao = ref.read(chatDaoProvider(widget.chatRoomId));
      await chatDao.sendMessage(text);
      _messageController.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync =
        ref.watch(chatMessagesProvider(widget.chatRoomId));

    return Scaffold(
      appBar: AppBar(title: Text(widget.recipientName)),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Center(child: Text(e.toString())),
              data: (messages) => ListView.builder(
                controller: _scrollController,
                reverse: true,
                itemCount: messages.length,
                itemBuilder: (context, i) {
                  return ChatMessageWidget(message: messages[i]);
                },
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        hintText: 'Message...',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: _sendMessage,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

