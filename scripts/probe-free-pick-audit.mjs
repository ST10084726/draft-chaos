import { createClient } from '@supabase/supabase-js';

const sb = createClient(process.env.VITE_SUPABASE_URL, process.env.VITE_SUPABASE_ANON_KEY, {
  auth: { persistSession: false },
});
await sb.auth.signInAnonymously();

const q = async (label, filter) => {
  let query = sb
    .from('draft_picks')
    .select('id,price_paid,allocation_kind,is_auto_filled,item_name,created_at')
    .order('created_at', { ascending: false })
    .limit(25);
  for (const [k, v] of Object.entries(filter)) {
    if (k === 'gt') query = query.gt(v[0], v[1]);
    else if (k === 'eq') query = query.eq(v[0], v[1]);
  }
  const { data, error } = await query;
  console.log(label, error?.message ?? null, {
    count: data?.length ?? 0,
    sample: (data ?? []).slice(0, 5),
  });
};

await q('forced_nonzero', { eq: ['allocation_kind', 'forced'], gt: ['price_paid', 0] });
await q('gifted_nonzero', { eq: ['allocation_kind', 'gifted'], gt: ['price_paid', 0] });
await q('autofill_paid', { eq: ['is_auto_filled', true], gt: ['price_paid', 0] });
await q('forced_zero_ok', { eq: ['allocation_kind', 'forced'], eq2: ['price_paid', 0] });

const { data: forcedZero } = await sb
  .from('draft_picks')
  .select('id')
  .eq('allocation_kind', 'forced')
  .eq('price_paid', 0)
  .limit(1000);
const { data: forcedBad } = await sb
  .from('draft_picks')
  .select('id,price_paid,item_name')
  .eq('allocation_kind', 'forced')
  .gt('price_paid', 0)
  .limit(1000);
const { data: autoPaid } = await sb
  .from('draft_picks')
  .select('id,price_paid,allocation_kind,item_name')
  .eq('is_auto_filled', true)
  .gt('price_paid', 0)
  .limit(1000);

console.log(
  JSON.stringify(
    {
      forced_zero_sample_count: forcedZero?.length ?? 0,
      forced_nonzero_count: forcedBad?.length ?? 0,
      forced_nonzero_sample: (forcedBad ?? []).slice(0, 10),
      autofill_paid_count: autoPaid?.length ?? 0,
      autofill_paid_sample: (autoPaid ?? []).slice(0, 10),
    },
    null,
    2,
  ),
);
