import { CallableRequest } from 'firebase-functions/v2/https';

export function healthCheckHandler(request: CallableRequest) {
  const uid = request.auth?.uid ?? null;
  return {
    status: 'ok',
    uid,
    timestamp: new Date().toISOString(),
  };
}
