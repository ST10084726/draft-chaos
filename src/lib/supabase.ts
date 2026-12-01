import { createClient, type SupabaseClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

export type SupabaseConfigStatus = {
  configured: boolean;
  hasUrl: boolean;
  hasAnonKey: boolean;
  /** Host only — never log or return the full URL with credentials. */
  projectHost: string | null;
};

function projectHostFromUrl(url: string | undefined): string | null {
  if (!url) return null;
  try {
    return new URL(url).host;
  } catch {
    return null;
  }
}

/** Safe config check for diagnostics — never exposes key material. */
export function getSupabaseConfigStatus(): SupabaseConfigStatus {
  const hasUrl = Boolean(supabaseUrl && String(supabaseUrl).trim());
  const hasAnonKey = Boolean(supabaseAnonKey && String(supabaseAnonKey).trim());
  return {
    configured: hasUrl && hasAnonKey,
    hasUrl,
    hasAnonKey,
    projectHost: projectHostFromUrl(supabaseUrl),
  };
}

let client: SupabaseClient | null = null;

/**
 * Lazily creates the browser Supabase client using the public anon key only.
 * Throws a non-sensitive error if env vars are missing.
 */
export function getSupabase(): SupabaseClient {
  const status = getSupabaseConfigStatus();
  if (!status.configured) {
    throw new Error(
      'Supabase is not configured. Set VITE_SUPABASE_URL and VITE_SUPABASE_ANON_KEY in your local .env (see .env.example).',
    );
  }
  if (!client) {
    client = createClient(supabaseUrl!, supabaseAnonKey!, {
      auth: {
        persistSession: true,
        autoRefreshToken: true,
        detectSessionInUrl: false,
      },
    });
  }
  return client;
}
