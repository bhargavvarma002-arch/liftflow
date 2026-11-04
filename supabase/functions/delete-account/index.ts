import { deleteAccountHandler } from '../_shared/account_deletion.mjs';
Deno.serve((request) => deleteAccountHandler(request, {
  url: Deno.env.get('SUPABASE_URL') ?? '',
  anonKey: Deno.env.get('SUPABASE_ANON_KEY') ?? '',
  serviceKey: Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
}));
