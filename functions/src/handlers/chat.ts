import {
  FieldValue,
  Firestore,
  getFirestore,
  Timestamp,
} from 'firebase-admin/firestore';
import { FirestoreEvent, QueryDocumentSnapshot } from 'firebase-functions/v2/firestore';
import { logger } from 'firebase-functions/v2';

import { buildChatRoomUpdate } from '../lib/chat';

export async function syncChatLastMessageHandler(
  event: FirestoreEvent<
    QueryDocumentSnapshot | undefined,
    { chatRoomId: string; messageId: string }
  >,
  db: Firestore = getFirestore()
) {
  const snap = event.data;
  if (!snap) return;

  const data = snap.data() as {
    senderId?: string;
    text?: string;
    timestamp?: Timestamp;
  };

  if (!data.senderId || !data.text) {
    logger.warn('syncChatLastMessage: missing senderId or text', {
      chatRoomId: event.params.chatRoomId,
      messageId: event.params.messageId,
    });
    return;
  }

  const patch = buildChatRoomUpdate(
    {
      senderId: data.senderId,
      text: data.text,
      timestamp: data.timestamp,
    },
    FieldValue.serverTimestamp()
  );

  await db.collection('chats').doc(event.params.chatRoomId).set(patch, { merge: true });

  logger.info('syncChatLastMessage: updated room', {
    chatRoomId: event.params.chatRoomId,
  });
}
