import test from 'node:test';
import assert from 'node:assert/strict';
import { entitlementHandler, revenueCatWebhookHandler } from '../../functions/_shared/billing.mjs';

const id = '11111111-1111-4111-8111-111111111111';
const config = { url:'https://project.example', anonKey:'public-test', serviceKey:'service-test', revenueCatSecret:'provider-test', entitlementId:'premium', webhookAuthorization:'Bearer webhook-test' };
const clock = () => new Date('2026-10-31T12:00:00Z');
function fixtures({ expiry = '2026-11-10T00:00:00Z', allow = true } = {}) {
  const requests = [];
  const fetcher = async (url, options = {}) => {
    requests.push({url, options});
    if (url.endsWith('/auth/v1/user')) return Response.json({id});
    if (url.endsWith('/reserve_entitlement_verification')) return Response.json(allow);
    if (url.includes('api.revenuecat.com')) return Response.json({subscriber:{entitlements:{premium:{expires_date:expiry}}}});
    if (url.endsWith('/record_verified_entitlement')) return new Response(null, {status:204});
    if (url.includes('/entitlements?')) return Response.json([{is_active: typeof expiry === 'string' && Date.parse(expiry) > clock().getTime(), expires_at:expiry, verified_at:clock().toISOString(), source:'revenuecat'}]);
    throw new Error('unexpected request');
  };
  return {requests, fetcher};
}
test('verification requires authenticated account and uses provider expiry', async () => {
  const {requests,fetcher} = fixtures();
  const response = await entitlementHandler(new Request('https://edge.test', {headers:{Authorization:'Bearer user-token'}}),config,fetcher,clock);
  const body = await response.json();
  assert.equal(response.status,200); assert.equal(body.active,true); assert.equal(body.source,'revenuecat');
  const write = requests.find((r) => r.url.endsWith('/record_verified_entitlement'));
  const args = JSON.parse(write.options.body); assert.equal(args.p_user_id,id); assert.equal(args.p_active,true);
  assert.equal(args.p_verified_at,'2026-10-31T12:00:00.000Z');
  assert.equal(requests[0].options.headers.Authorization,'Bearer user-token');
});
test('missing bearer, missing configuration, and rate limits do not grant access', async () => {
  const f = fixtures({allow:false});
  assert.equal((await entitlementHandler(new Request('https://edge.test'),config,f.fetcher,clock)).status,401);
  assert.equal((await entitlementHandler(new Request('https://edge.test'),{...config,serviceKey:''},f.fetcher,clock)).status,503);
  assert.equal((await entitlementHandler(new Request('https://edge.test',{headers:{Authorization:'Bearer user-token'}}),config,f.fetcher,clock)).status,429);
  assert.equal(f.requests.some((r) => r.url.includes('api.revenuecat.com')),false);
});
test('expired or missing expiry never grants a subscription', async () => {
  for (const expiry of ['2026-01-01T00:00:00Z', null]) {
    const f=fixtures({expiry});
    const result=await entitlementHandler(new Request('https://edge.test',{headers:{Authorization:'Bearer user-token'}}),config,f.fetcher,clock);
    assert.equal((await result.json()).active,false);
  }
});
test('webhook checks authorization and verifies provider instead of trusting event entitlement', async () => {
  const f=fixtures();
  const payload=JSON.stringify({event:{id:'event-1',app_user_id:id,entitlement_ids:['fake'],type:'CANCELLATION'}});
  const request = (authorization) => new Request('https://edge.test',{method:'POST',headers:{Authorization:authorization},body:payload});
  assert.equal((await revenueCatWebhookHandler(request('wrong'),config,f.fetcher,clock)).status,401);
  assert.equal(f.requests.length,0);
  assert.equal((await revenueCatWebhookHandler(request(config.webhookAuthorization),config,f.fetcher,clock)).status,200);
  const write=f.requests.find((r) => r.url.endsWith('/record_verified_entitlement'));
  assert.equal(JSON.parse(write.options.body).p_event_id,'event-1');
  assert.equal(JSON.parse(write.options.body).p_active,true);
});

test('a stale provider result returns the committed newer entitlement', async () => {
  const f=fixtures();
  const fetcher=async (url, options) => url.includes('/entitlements?')
    ? Response.json([{is_active:false,expires_at:'2026-10-30T00:00:00Z',verified_at:'2026-10-31T12:00:05Z',source:'revenuecat'}])
    : f.fetcher(url,options);
  const response=await entitlementHandler(new Request('https://edge.test',{headers:{Authorization:'Bearer user-token'}}),config,fetcher,clock);
  assert.equal((await response.json()).active,false);
});
test('malformed provider response does not write an entitlement', async () => {
  const f=fixtures();
  const fetcher=async (url, options) => url.includes('api.revenuecat.com') ? Response.json({}) : f.fetcher(url,options);
  const response=await entitlementHandler(new Request('https://edge.test',{headers:{Authorization:'Bearer user-token'}}),config,fetcher,clock);
  assert.equal(response.status,503);
  assert.equal(f.requests.some((r) => r.url.endsWith('/record_verified_entitlement')),false);
});
