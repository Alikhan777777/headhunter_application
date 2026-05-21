import { expect } from 'chai';
import firebaseFunctionsTest from 'firebase-functions-test';
import { Firestore } from 'firebase-admin/firestore';

import { syncChatLastMessageHandler } from '../../src/handlers/chat';

const projectId = 'headhunter-application';
const fft = firebaseFunctionsTest({ projectId });

function mockFirestore(): { db: Firestore; writes: Array<{ path: string; data: unknown }> } {
  const writes: Array<{ path: string; data: unknown }> = [];
  const db = {
    collection: (name: string) => ({
      doc: (id: string) => ({
        set: async (data: unknown) => {
          writes.push({ path: `${name}/${id}`, data });
        },
      }),
    }),
  } as unknown as Firestore;
  return { db, writes };
}

describe('syncChatLastMessageHandler', () => {
  after(() => {
    fft.cleanup();
  });

  it('writes lastMessage to the chat room document', async () => {
    const snap = fft.firestore.makeDocumentSnapshot(
      {
        senderId: 'userA',
        senderEmail: 'a@test.com',
        text: 'Hello from test',
        timestamp: new Date(),
      },
      'chats/userA_userB/messages/msg1'
    );

    const { db, writes } = mockFirestore();
    await syncChatLastMessageHandler(
      {
        data: snap,
        params: { chatRoomId: 'userA_userB', messageId: 'msg1' },
      } as Parameters<typeof syncChatLastMessageHandler>[0],
      db
    );

    expect(writes).to.have.length(1);
    expect(writes[0].path).to.equal('chats/userA_userB');
    expect((writes[0].data as { lastMessage: string }).lastMessage).to.equal(
      'Hello from test'
    );
  });

  it('skips when text is missing', async () => {
    const snap = fft.firestore.makeDocumentSnapshot(
      { senderId: 'userA' },
      'chats/userA_userB/messages/msg2'
    );

    const { db, writes } = mockFirestore();
    await syncChatLastMessageHandler(
      {
        data: snap,
        params: { chatRoomId: 'userA_userB', messageId: 'msg2' },
      } as Parameters<typeof syncChatLastMessageHandler>[0],
      db
    );

    expect(writes).to.have.length(0);
  });
});
