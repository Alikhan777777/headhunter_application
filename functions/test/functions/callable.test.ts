import { expect } from 'chai';
import { CallableRequest, HttpsError } from 'firebase-functions/v2/https';

import { healthCheckHandler } from '../../src/handlers/health';
import { validateProfileHandler } from '../../src/handlers/profile';

function mockRequest(
  data: Record<string, unknown>,
  auth?: { uid: string }
): CallableRequest {
  return {
    data,
    auth: auth ? { uid: auth.uid, token: {} } : undefined,
    rawRequest: {},
    acceptsStreaming: false,
  } as unknown as CallableRequest;
}

describe('callable handlers', () => {
  describe('healthCheckHandler', () => {
    it('returns ok status', () => {
      const result = healthCheckHandler(mockRequest({}));
      expect(result.status).to.equal('ok');
      expect(result.timestamp).to.be.a('string');
      expect(result.uid).to.equal(null);
    });

    it('includes uid when auth is present', () => {
      const result = healthCheckHandler(mockRequest({}, { uid: 'test-user-123' }));
      expect(result.uid).to.equal('test-user-123');
    });
  });

  describe('validateProfileHandler', () => {
    it('returns sanitized displayName for valid input', () => {
      const result = validateProfileHandler(
        mockRequest({
          email: 'jane@example.com',
          displayName: '  Jane  ',
          role: 'employee',
        })
      );
      expect(result.ok).to.equal(true);
      expect(result.displayName).to.equal('Jane');
      expect(result.role).to.equal('employee');
    });

    it('throws invalid-argument for bad role', () => {
      expect(() =>
        validateProfileHandler(
          mockRequest({
            email: 'jane@example.com',
            displayName: 'Jane',
            role: 'boss',
          })
        )
      ).to.throw(HttpsError);
    });
  });
});
