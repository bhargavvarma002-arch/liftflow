import { identify, json, limitedBody, rpc } from './billing.mjs';

const actions = new Set(['explain', 'substitute', 'summary', 'suggest']);
const contexts = new Set(['goal', 'experience', 'training_days', 'session_minutes']);
function validate(input, catalog) {
  if (!input || typeof input !== 'object' || Array.isArray(input) ||
      Object.keys(input).some((key) => !['action','context','allowed_exercise_ids'].includes(key)) || !actions.has(input.action) ||
      !Array.isArray(input.allowed_exercise_ids) || input.allowed_exercise_ids.length < 1 || input.allowed_exercise_ids.length > 25 ||
      new Set(input.allowed_exercise_ids).size !== input.allowed_exercise_ids.length ||
      input.allowed_exercise_ids.some((id) => typeof id !== 'string' || !Object.hasOwn(catalog,id)) ||
      !input.context || typeof input.context !== 'object' || Array.isArray(input.context) ||
      Object.keys(input.context).some((key) => !contexts.has(key))) return false;
  const c=input.context;
  return (c.goal === undefined || ['build_muscle','strength','general_fitness','fat_loss_support','endurance'].includes(c.goal)) &&
    (c.experience === undefined || ['beginner','intermediate','advanced'].includes(c.experience)) &&
    (c.training_days === undefined || Number.isInteger(c.training_days) && c.training_days >= 2 && c.training_days <= 6) &&
    (c.session_minutes === undefined || Number.isInteger(c.session_minutes) && c.session_minutes >= 30 && c.session_minutes <= 90);
}
function fallback(input) {
  const explanations = {
    explain:'Use exercises that fit your equipment and training schedule. Start with a weight you choose and can control.',
    substitute:'Choose an available movement that you can perform with control. Adjust the exercise to your preferences.',
    summary:'Review completed sets in your workout history before deciding what to change.',
    suggest:'Choose a manageable weight, record your sets, and use completed workouts to guide future changes.',
  };
  return {source:'rules',suggestion:{explanation:explanations[input.action],exercise_id:input.allowed_exercise_ids[0]},unavailable_reason:'AI is unavailable; showing a rules-based suggestion.'};
}
function validSuggestion(result, allowed) {
  if (!result || typeof result !== 'object' || Array.isArray(result) ||
      Object.keys(result).some((key) => !['explanation','exercise_id','sets','reps'].includes(key)) ||
      typeof result.explanation !== 'string' || result.explanation.trim().length < 1 || result.explanation.length > 500 ||
      /\b(?:diagnos\w*|treat\w*|cur(?:e|es|ed|ing)|injur\w*|rehabilitat\w*|medication\w*|disease\w*)\b/i.test(result.explanation) ||
      (result.exercise_id !== undefined && !allowed.includes(result.exercise_id)) ||
      (result.sets !== undefined && (!Number.isInteger(result.sets) || result.sets < 1 || result.sets > 5)) ||
      (result.reps !== undefined && (!Number.isInteger(result.reps) || result.reps < 1 || result.reps > 30))) return false;
  return true;
}
export async function coachingHandler(request, config, catalog, fetcher = fetch) {
  if (request.method !== 'POST') return json(405,{error:'method_not_allowed'});
  try {
    if (new URL(config.url).protocol !== 'https:' || !config.anonKey || !config.serviceKey) return json(503,{error:'service_not_configured'});
  } catch { return json(503,{error:'service_not_configured'}); }
  try {
    const user = await identify(config,fetcher,request.headers.get('authorization'));
    if (!user) return json(401,{error:'authentication_required'});
    let input;
    try { input = JSON.parse(await limitedBody(request,16384)); }
    catch { return json(400,{error:'invalid_request'}); }
    if (!validate(input,catalog)) return json(400,{error:'invalid_request'});
    // The service-only SQL function checks the server entitlement and
    // atomically reserves a bounded number of requests per account/day.
    if (await rpc(config,fetcher,'reserve_ai_request',{p_user_id:user,p_daily_limit:20}) !== true) {
      return json(403,{error:'premium_or_rate_limit'});
    }
    // A history summary needs real, validated workout data; until available,
    // do not ask a model to invent a personalized summary.
    if (input.action === 'summary' || !config.aiKey || !config.aiModel || !config.aiUrl) return json(200,fallback(input));
    try {
      if (new URL(config.aiUrl).protocol !== 'https:') return json(200,fallback(input));
      const exerciseCatalog = input.allowed_exercise_ids.map((id) => ({id,name:catalog[id]}));
      const provider = await fetcher(config.aiUrl,{
        method:'POST',signal:AbortSignal.timeout(12000),redirect:'error',
        headers:{Authorization:`Bearer ${config.aiKey}`,'Content-Type':'application/json'},
        body:JSON.stringify({model:config.aiModel,temperature:0.2,max_tokens:250,
          response_format:{type:'json_object'},messages:[
            {role:'system',content:'Return JSON only with explanation and optional exercise_id, sets, reps. Use only supplied exercise IDs. Never diagnose, claim injury safety, prescribe medical treatment, invent weight, or claim knowledge of the user’s workout history or performance. Offer cautious optional training guidance.'},
            {role:'user',content:JSON.stringify({action:input.action,context:input.context,exercises:exerciseCatalog})},
          ]}),
      });
      if (!provider.ok) return json(200,fallback(input));
      const data=JSON.parse(await limitedBody(provider,65536));
      const text=data?.choices?.[0]?.message?.content;
      if (typeof text !== 'string' || text.length > 4096) return json(200,fallback(input));
      const suggestion=JSON.parse(text);
      if (!validSuggestion(suggestion,input.allowed_exercise_ids)) return json(200,fallback(input));
      return json(200,{source:'ai',suggestion});
    } catch { return json(200,fallback(input)); }
  } catch { return json(503,{error:'service_unavailable'}); }
}
