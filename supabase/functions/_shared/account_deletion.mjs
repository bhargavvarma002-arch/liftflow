import { json, limitedBody } from './billing.mjs';

// A recent provider sign-in is required. Refreshing a token does not update the
// trusted account's last_sign_in_at and cannot bypass this requirement.
export async function deleteAccountHandler(request, config, fetcher = fetch, clock = () => new Date()) {
  if(request.method !== 'POST') return json(405,{error:'method_not_allowed'});
  if(!config.url?.startsWith('https://') || !config.anonKey || !config.serviceKey) return json(503,{error:'service_not_configured'});
  const authorization = request.headers.get('authorization');
  if(!/^Bearer [A-Za-z0-9._~-]+$/.test(authorization ?? '')) return json(401,{error:'authentication_required'});
  try {
    const payload = JSON.parse(await limitedBody(request,256));
    if(payload?.confirmation !== 'DELETE' || Object.keys(payload).some((key) => key !== 'confirmation')) return json(400,{error:'explicit_confirmation_required'});
    const identified = await fetcher(`${config.url}/auth/v1/user`,{headers:{apikey:config.anonKey,Authorization:authorization},signal:AbortSignal.timeout(10000)});
    if(!identified.ok) return json(401,{error:'authentication_required'});
    const user = await identified.json();
    if(!/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(user.id ?? '')) return json(401,{error:'authentication_required'});
    const age = clock().getTime() - Date.parse(user.last_sign_in_at);
    if(!Number.isFinite(age) || age < 0 || age > 10 * 60 * 1000) return json(403,{error:'recent_sign_in_required'});
    const deletion = await fetcher(`${config.url}/auth/v1/admin/users/${encodeURIComponent(user.id)}`,{method:'DELETE',headers:{apikey:config.serviceKey,Authorization:`Bearer ${config.serviceKey}`,'Content-Type':'application/json'},body:JSON.stringify({should_soft_delete:false}),signal:AbortSignal.timeout(10000)});
    if(!deletion.ok) return json(503,{error:'deletion_not_confirmed'});
    return json(200,{deleted:true});
  } catch { return json(503,{error:'deletion_not_confirmed'}); }
}
