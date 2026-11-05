import test from 'node:test';
import assert from 'node:assert/strict';
import { coachingHandler } from '../../functions/_shared/coaching.mjs';
const id='11111111-1111-4111-8111-111111111111', exercise='aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
const catalog={[exercise]:'Example exercise'};
const config={url:'https://project.example',anonKey:'public-test',serviceKey:'service-test'};
const input={action:'suggest',context:{goal:'strength',training_days:3},allowed_exercise_ids:[exercise]};
function request(data=input, auth='Bearer user-token') { return new Request('https://edge.test',{method:'POST',headers:{Authorization:auth},body:JSON.stringify(data)}); }
function backend({allowed=true, aiResult, providerStatus=200}={}) {
  const calls=[];
  const fetcher=async(url, options={}) => {
    calls.push({url,options});
    if (url.endsWith('/auth/v1/user')) return Response.json({id});
    if (url.endsWith('/reserve_ai_request')) return Response.json(allowed);
    if (url === 'https://provider.test/chat') return Response.json({choices:[{message:{content:JSON.stringify(aiResult)}}]},{status:providerStatus});
    throw Error('unexpected request');
  };
  return {fetcher,calls};
}
test('authentication and server-side entitlement are required',async()=>{
  const f=backend({allowed:false});
  assert.equal((await coachingHandler(request(input,''),config,catalog,f.fetcher)).status,401);
  assert.equal((await coachingHandler(request(),config,catalog,f.fetcher)).status,403);
});
test('unavailable provider yields explicitly labelled rules fallback',async()=>{
  const f=backend();
  const response=await coachingHandler(request(),config,catalog,f.fetcher);
  const data=await response.json(); assert.equal(data.source,'rules'); assert.equal(data.suggestion.exercise_id,exercise);
  assert.match(data.unavailable_reason,/rules-based/); assert.equal(f.calls.length,2);
});
test('rejects personal free text and exercises outside the server catalog',async()=>{
  const f=backend();
  assert.equal((await coachingHandler(request({...input,context:{notes:'private'}}),config,catalog,f.fetcher)).status,400);
  assert.equal((await coachingHandler(request({...input,allowed_exercise_ids:['unknown']}),config,catalog,f.fetcher)).status,400);
  assert.equal(f.calls.some((c)=>c.url.endsWith('/reserve_ai_request')),false);
});
test('validates structured provider output and never accepts an invented load',async()=>{
  const configured={...config,aiKey:'test-only',aiModel:'test-model',aiUrl:'https://provider.test/chat'};
  let f=backend({aiResult:{explanation:'Train with control.',exercise_id:exercise,sets:3,reps:8}});
  let response=await coachingHandler(request(),configured,catalog,f.fetcher);
  assert.equal((await response.json()).source,'ai');
  f=backend({aiResult:{explanation:'Try this.',exercise_id:exercise,weight_kg:100}});
  response=await coachingHandler(request(),configured,catalog,f.fetcher);
  assert.equal((await response.json()).source,'rules');
  f=backend({aiResult:{explanation:'This exercise treats your injury.',exercise_id:exercise}});
  response=await coachingHandler(request(),configured,catalog,f.fetcher);
  assert.equal((await response.json()).source,'rules');
});
test('history summaries never invent data when no history is supplied',async()=>{
  const f=backend({aiResult:{explanation:'You improved by 10 percent.'}});
  const configured={...config,aiKey:'test-only',aiModel:'test-model',aiUrl:'https://provider.test/chat'};
  const response=await coachingHandler(request({...input,action:'summary'}),configured,catalog,f.fetcher);
  assert.equal((await response.json()).source,'rules');
  assert.equal(f.calls.some((c)=>c.url==='https://provider.test/chat'),false);
});
