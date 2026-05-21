import 'package:cloud_firestore/cloud_firestore.dart';

/// Inbox row for a 1:1 chat between two authenticated users.
class ChatConversation {
  const ChatConversation({
    required this.chatRoomId,
    required this.otherUserId,
    required this.otherDisplayName,
    required this.otherRole,
    this.lastMessage = '',
    this.lastMessageAt,
  });

  final String chatRoomId;
  final String otherUserId;
  final String otherDisplayName;
  final String otherRole;
  final String lastMessage;
  final DateTime? lastMessageAt;

  factory ChatConversation.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String currentUserId,
  ) {
    final data = doc.data() ?? {};
    final participantIds =
        List<String>.from(data['participantIds'] as List? ?? const []);
    final participants =
        Map<String, dynamic>.from(data['participants'] as Map? ?? {});

    String otherId = '';
    for (final id in participantIds) {
      if (id != currentUserId) {
        otherId = id;
        break;
      }
    }

    final otherData = Map<String, dynamic>.from(
      participants[otherId] as Map? ?? {},
    );

    final lastAt = data['lastMessageAt'];
    return ChatConversation(
      chatRoomId: doc.id,
      otherUserId: otherId,
      otherDisplayName: (otherData['displayName'] as String?) ?? 'User',
      otherRole: (otherData['role'] as String?) ?? '',
      lastMessage: (data['lastMessage'] as String?) ?? '',
      lastMessageAt: lastAt is Timestamp ? lastAt.toDate() : null,
    );
  }
}
