import { coachingHandler } from '../_shared/coaching.mjs';
import catalog from '../_shared/exercise_catalog.json' with { type: 'json' };
const config = {
  url: Deno.env.get('SUPABASE_URL') ?? '',
  anonKey: Deno.env.get('SUPABASE_ANON_KEY') ?? '',
  serviceKey: Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
  aiKey: Deno.env.get('AI_PROVIDER_API_KEY') ?? '',
  aiModel: Deno.env.get('AI_MODEL') ?? '',
  aiUrl: Deno.env.get('AI_API_URL') ?? '',
};
Deno.serve((request) => coachingHandler(request, config, catalog));
