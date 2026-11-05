export const json = (status, data) => new Response(JSON.stringify(data), {
  status, headers: { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' },
});
const uidPattern = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

function ready(config) {
  try {
    return new URL(config.url).protocol === 'https:' && !!config.anonKey && !!config.serviceKey &&
      !!config.revenueCatSecret && !!config.entitlementId;
  } catch { return false; }
}
export async function rpc(config, fetcher, name, body) {
  const response = await fetcher(`${config.url}/rest/v1/rpc/${name}`, {
    method: 'POST', headers: { apikey: config.serviceKey, Authorization: `Bearer ${config.serviceKey}`, 'Content-Type': 'application/json' }, body: JSON.stringify(body),
    signal: AbortSignal.timeout(10000),
  });
  if (!response.ok) throw new Error('backend_unavailable');
  const text = await response.text();
  return text ? JSON.parse(text) : null;
}
export async function identify(config, fetcher, authorization) {
  if (!/^Bearer [A-Za-z0-9._~-]+$/.test(authorization ?? '')) return null;
  const response = await fetcher(`${config.url}/auth/v1/user`, {
    headers: { apikey: config.anonKey, Authorization: authorization }, signal: AbortSignal.timeout(10000),
  });
  if (!response.ok) return null;
  const data = await response.json();
  return typeof data.id === 'string' && uidPattern.test(data.id) ? data.id : null;
}
async function verifySubscriber(config, fetcher, userId, observedAt, eventId = null) {
  const response = await fetcher(`https://api.revenuecat.com/v1/subscribers/${encodeURIComponent(userId)}`, {
    headers: { Authorization: `Bearer ${config.revenueCatSecret}`, Accept: 'application/json' }, signal: AbortSignal.timeout(10000),
  });
  if (!response.ok) throw new Error('provider_unavailable');
  const data = await response.json();
  if (!data?.subscriber || !data.subscriber.entitlements || typeof data.subscriber.entitlements !== 'object' || Array.isArray(data.subscriber.entitlements)) throw new Error('invalid_provider_response');
  const item = data.subscriber.entitlements[config.entitlementId];
  const rawExpiry = item?.expires_date;
  const expiry = typeof rawExpiry === 'string' ? Date.parse(rawExpiry) : NaN;
  const active = Number.isFinite(expiry) && expiry > Date.parse(observedAt);
  const expiresAt = Number.isFinite(expiry) ? new Date(expiry).toISOString() : null;
  await rpc(config, fetcher, 'record_verified_entitlement', {
    p_user_id: userId, p_active: active, p_expires_at: expiresAt, p_verified_at: observedAt, p_event_id: eventId,
  });
  // A later verification may have completed first. Return the committed row,
  // not this response, so a stale provider reply cannot grant stale access.
  const current = await fetcher(`${config.url}/rest/v1/entitlements?select=is_active,expires_at,verified_at,source&user_id=eq.${encodeURIComponent(userId)}`, {
    headers: { apikey: config.serviceKey, Authorization: `Bearer ${config.serviceKey}` }, signal: AbortSignal.timeout(10000),
  });
  if (!current.ok) throw new Error('backend_unavailable');
  const rows = await current.json();
  if (!Array.isArray(rows) || rows.length !== 1 || typeof rows[0].is_active !== 'boolean' ||
      rows[0].source !== 'revenuecat' || !Number.isFinite(Date.parse(rows[0].verified_at))) throw new Error('invalid_entitlement');
  return { active: rows[0].is_active, expires_at: rows[0].expires_at, verified_at: rows[0].verified_at, source: 'revenuecat' };
}
export async function entitlementHandler(request, config, fetcher = fetch, clock = () => new Date()) {
  if (request.method !== 'GET') return json(405, { error: 'method_not_allowed' });
  if (!ready(config)) return json(503, { error: 'service_not_configured' });
  try {
    const user = await identify(config, fetcher, request.headers.get('authorization'));
    if (!user) return json(401, { error: 'authentication_required' });
    const allowed = await rpc(config, fetcher, 'reserve_entitlement_verification', { p_user_id: user });
    if (allowed !== true) return json(429, { error: 'verification_rate_limit' });
    const observed = clock().toISOString();
    return json(200, await verifySubscriber(config, fetcher, user, observed));
  } catch { return json(503, { error: 'verification_unavailable' }); }
}
async function equalSecret(provided, expected) {
  if (typeof provided !== 'string' || typeof expected !== 'string' || !expected) return false;
  const encode = new TextEncoder();
  const [a, b] = await Promise.all([crypto.subtle.digest('SHA-256', encode.encode(provided)), crypto.subtle.digest('SHA-256', encode.encode(expected))]);
  let different = 0;
  const av = new Uint8Array(a), bv = new Uint8Array(b);
  for (let i = 0; i < av.length; i++) different |= av[i] ^ bv[i];
  return different === 0;
}
export async function limitedBody(request, maximum) {
  const reader = request.body?.getReader();
  if (!reader) return '';
  const chunks = []; let size = 0;
  while (true) {
    const {done, value} = await reader.read();
    if (done) break;
    size += value.byteLength;
    if (size > maximum) { await reader.cancel(); throw new Error('too_large'); }
    chunks.push(value);
  }
  const result = new Uint8Array(size); let offset = 0;
  for (const chunk of chunks) { result.set(chunk, offset); offset += chunk.byteLength; }
  return new TextDecoder().decode(result);
}
export async function revenueCatWebhookHandler(request, config, fetcher = fetch, clock = () => new Date()) {
  if (request.method !== 'POST') return json(405, { error: 'method_not_allowed' });
  if (!ready(config) || !config.webhookAuthorization) return json(503, { error: 'service_not_configured' });
  if (!await equalSecret(request.headers.get('authorization'), config.webhookAuthorization)) return json(401, { error: 'unauthorized' });
  try {
    const payload = JSON.parse(await limitedBody(request, 65536));
    const event = payload?.event;
    if (typeof event?.id !== 'string' || event.id.length < 1 || event.id.length > 200 ||
        typeof event?.app_user_id !== 'string' || !uidPattern.test(event.app_user_id)) {
      return json(400, { error: 'invalid_event' });
    }
    await verifySubscriber(config, fetcher, event.app_user_id, clock().toISOString(), event.id);
    return json(200, { received: true });
  } catch { return json(503, { error: 'verification_unavailable' }); }
}
