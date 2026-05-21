import 'package:cloud_firestore/cloud_firestore.dart';

import 'chat_conversation.dart';
import 'chat_message.dart';
import 'user_dao.dart';
import 'user_role.dart';

class ChatDao {
  ChatDao(this.userDao, this.chatRoomId);

  final UserDao userDao;
  final String chatRoomId;

  DocumentReference<Map<String, dynamic>> get _roomRef =>
      FirebaseFirestore.instance.collection('chats').doc(chatRoomId);

  CollectionReference<Map<String, dynamic>> get _messagesRef =>
      _roomRef.collection('messages');

  /// Creates or updates chat room metadata so both users see the thread.
  Future<void> ensureChatRoom({
    required String otherUserId,
    required String otherDisplayName,
    required UserRole otherRole,
  }) async {
    final uid = userDao.userId();
    final myRole = userDao.role();
    if (uid == null || myRole == null) {
      throw StateError('Not logged in');
    }

    await _roomRef.set({
      'participantIds': [uid, otherUserId],
      'participants': {
        uid: {
          'displayName': userDao.displayName(),
          'role': myRole.storageKey,
        },
        otherUserId: {
          'displayName': otherDisplayName,
          'role': otherRole.storageKey,
        },
      },
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> sendMessage(String text) async {
    final uid = userDao.userId();
    final email = userDao.email();
    if (uid == null || email == null) {
      throw StateError('Not logged in');
    }

    final message = ChatMessage(
      senderId: uid,
      senderEmail: email,
      text: text,
      timestamp: DateTime.now(),
    );

    await _messagesRef.add(message.toJson());
    await _roomRef.set({
      'lastMessage': text,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<List<ChatMessage>> getMessageStream() {
    return _messagesRef
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              ChatMessage.fromSnapshot(doc),
          ],
        );
  }

  static Stream<List<ChatConversation>> watchConversationsForUser(
    String userId,
  ) {
    return FirebaseFirestore.instance
        .collection('chats')
        .where('participantIds', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      final rows = snapshot.docs
          .map((doc) => ChatConversation.fromDoc(doc, userId))
          .where((c) => c.otherUserId.isNotEmpty)
          .toList();
      rows.sort((a, b) {
        final aTime = a.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime = b.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bTime.compareTo(aTime);
      });
      return rows;
    });
  }

  static String generateChatRoomId(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  static List<String> participantIdsFromRoomId(String chatRoomId) {
    return chatRoomId.split('_');
  }
}
