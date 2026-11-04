import { revenueCatWebhookHandler } from '../_shared/billing.mjs';
const config = {
  url: Deno.env.get('SUPABASE_URL') ?? '',
  anonKey: Deno.env.get('SUPABASE_ANON_KEY') ?? '',
  serviceKey: Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
  revenueCatSecret: Deno.env.get('REVENUECAT_SECRET_KEY') ?? '',
  entitlementId: Deno.env.get('REVENUECAT_ENTITLEMENT_ID') ?? '',
  webhookAuthorization: Deno.env.get('REVENUECAT_WEBHOOK_AUTHORIZATION') ?? '',
};
Deno.serve((request) => revenueCatWebhookHandler(request, config));
