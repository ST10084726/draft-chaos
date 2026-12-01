import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from 'react';
import type { Session, User } from '@supabase/supabase-js';
import { getSupabase, getSupabaseConfigStatus } from '@/lib/supabase';

type AuthContextValue = {
  user: User | null;
  session: Session | null;
  loading: boolean;
  configured: boolean;
  projectHost: string | null;
  error: string | null;
  ensureAnonymousSession: () => Promise<User>;
  signOut: () => Promise<void>;
};

const AuthContext = createContext<AuthContextValue | null>(null);

export function AuthProvider({ children }: { children: ReactNode }) {
  const status = getSupabaseConfigStatus();
  const [user, setUser] = useState<User | null>(null);
  const [session, setSession] = useState<Session | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (!status.configured) {
      setLoading(false);
      setError('Supabase is not configured. Add VITE_SUPABASE_URL and VITE_SUPABASE_ANON_KEY.');
      return;
    }

    const supabase = getSupabase();
    let mounted = true;

    supabase.auth.getSession().then(({ data, error: sessionError }) => {
      if (!mounted) return;
      if (sessionError) setError(sessionError.message);
      setSession(data.session);
      setUser(data.session?.user ?? null);
      setLoading(false);
    });

    const { data: sub } = supabase.auth.onAuthStateChange((_event, nextSession) => {
      setSession(nextSession);
      setUser(nextSession?.user ?? null);
    });

    return () => {
      mounted = false;
      sub.subscription.unsubscribe();
    };
  }, [status.configured]);

  const ensureAnonymousSession = useCallback(async () => {
    if (!status.configured) {
      throw new Error('Supabase is not configured');
    }
    const supabase = getSupabase();
    const existing = await supabase.auth.getSession();
    if (existing.data.session?.user) {
      setSession(existing.data.session);
      setUser(existing.data.session.user);
      return existing.data.session.user;
    }

    const { data, error: signInError } = await supabase.auth.signInAnonymously();
    if (signInError || !data.user) {
      const message = signInError?.message ?? 'Anonymous sign-in failed';
      setError(message);
      throw new Error(message);
    }
    setSession(data.session);
    setUser(data.user);
    setError(null);
    return data.user;
  }, [status.configured]);

  const signOut = useCallback(async () => {
    if (!status.configured) return;
    await getSupabase().auth.signOut();
    setUser(null);
    setSession(null);
  }, [status.configured]);

  const value = useMemo<AuthContextValue>(
    () => ({
      user,
      session,
      loading,
      configured: status.configured,
      projectHost: status.projectHost,
      error,
      ensureAnonymousSession,
      signOut,
    }),
    [user, session, loading, status.configured, status.projectHost, error, ensureAnonymousSession, signOut],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

// Hook colocated with provider for a single auth module (fast-refresh warning is acceptable).
// eslint-disable-next-line react-refresh/only-export-components
export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
}
