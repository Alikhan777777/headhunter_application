import * as admin from 'firebase-admin';
import { onDocumentCreated } from 'firebase-functions/v2/firestore';
import { onCall } from 'firebase-functions/v2/https';

import { syncChatLastMessageHandler } from './handlers/chat';
import { healthCheckHandler } from './handlers/health';
import { validateProfileHandler } from './handlers/profile';

admin.initializeApp();

export { buildChatRoomId, buildChatRoomUpdate, isParticipant } from './lib/chat';
export { sanitizeDisplayName, validateUserProfile } from './lib/users';
export { healthCheckHandler, validateProfileHandler, syncChatLastMessageHandler };

export const syncChatLastMessage = onDocumentCreated(
  'chats/{chatRoomId}/messages/{messageId}',
  syncChatLastMessageHandler
);

export const healthCheck = onCall(healthCheckHandler);

export const validateProfile = onCall(validateProfileHandler);
