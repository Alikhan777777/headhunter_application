import { CallableRequest, HttpsError } from 'firebase-functions/v2/https';

import { sanitizeDisplayName, validateUserProfile } from '../lib/users';

export function validateProfileHandler(request: CallableRequest) {
  const { email, displayName, role } = request.data ?? {};
  const error = validateUserProfile({ email, displayName, role });
  if (error) {
    throw new HttpsError('invalid-argument', error);
  }
  return {
    ok: true,
    displayName: sanitizeDisplayName(String(displayName)),
    role,
  };
}
