import test from 'node:test';
import assert from 'node:assert/strict';
import {deleteAccountHandler} from '../../functions/_shared/account_deletion.mjs';
const id = '11111111-1111-4111-8111-111111111111';
const config = {url:'https://project.example',anonKey:'public-test',serviceKey:'private-test'};
const now = () => new Date('2026-11-04T12:00:00Z');
function request(body={confirmation:'DELETE'}, token='Bearer user-token') { return new Request('https://edge.test',{method:'POST',headers:{Authorization:token},body:JSON.stringify(body)}); }
test('deletes only the server-authenticated account after recent sign-in',async() => {
  const calls=[];
  const response=await deleteAccountHandler(request(),config,async(url,options) => { calls.push({url,options}); return url.endsWith('/user') ? Response.json({id,last_sign_in_at:'2026-11-04T11:59:00Z'}) : Response.json({}); },now);
  assert.equal(response.status,200); assert.deepEqual(await response.json(),{deleted:true});
  assert.equal(calls[1].url,`${config.url}/auth/v1/admin/users/${id}`);
  assert.equal(calls[1].options.method,'DELETE');
  assert.equal(calls[1].options.headers.Authorization,'Bearer private-test');
});
test('rejects forged target, missing confirmation and invalid authentication',async() => {
  const never=async() => { throw new Error('must not be called'); };
  assert.equal((await deleteAccountHandler(request({confirmation:'DELETE',user_id:id}),config,never,now)).status,400);
  assert.equal((await deleteAccountHandler(request({confirmation:'yes'}),config,never,now)).status,400);
  assert.equal((await deleteAccountHandler(request({},'bad'),config,never,now)).status,401);
  assert.equal((await deleteAccountHandler(request(),config,async() => new Response(null,{status:401}),now)).status,401);
});
test('old, missing and future sign-in timestamps cannot authorize deletion',async() => {
  for(const date of ['2026-10-01T00:00:00Z',null,'2026-11-05T00:00:00Z']) {
    let count=0;
    const response=await deleteAccountHandler(request(),config,async() => {count++; return Response.json({id,last_sign_in_at:date});},now);
    assert.equal(response.status,403);assert.equal(count,1);
  }
});
test('provider failure never reports successful deletion',async() => {
  const response=await deleteAccountHandler(request(),config,async(url) => url.endsWith('/user') ? Response.json({id,last_sign_in_at:'2026-11-04T12:00:00Z'}) : new Response(null,{status:500}),now);
  assert.equal(response.status,503);assert.equal((await response.json()).deleted,undefined);
});
