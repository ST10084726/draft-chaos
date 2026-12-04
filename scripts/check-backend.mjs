/**
 * Readiness probe for Draft Chaos multiplayer (anon key only).
 * Usage: npm run backend:check
 */
import { createClient } from '@supabase/supabase-js';

const url = process.env.VITE_SUPABASE_URL;
const key = process.env.VITE_SUPABASE_ANON_KEY;

if (!url || !key) {
  console.error('Missing VITE_SUPABASE_URL / VITE_SUPABASE_ANON_KEY');
  process.exit(1);
}

const sb = createClient(url, key, {
  auth: { persistSession: false, autoRefreshToken: false },
});

async function probeRpc(name, args) {
  const { data, error } = await sb.rpc(name, args);
  if (!error) return { exists: true, ok: true, data };
  const m = `${error.message ?? ''} ${error.details ?? ''} ${error.code ?? ''}`;
  if (/Could not find the function|PGRST202|does not exist/i.test(m)) {
    return { exists: false, msg: m.slice(0, 140) };
  }
  return { exists: true, rejected: true, msg: m.slice(0, 180), data: null };
}

async function tableCount(name) {
  const { count, error } = await sb.from(name).select('*', { count: 'exact', head: true });
  if (error) return { ok: false, msg: error.message };
  return { ok: true, count };
}

async function subscribeTable(table) {
  return new Promise((resolve) => {
    const channel = sb.channel(`probe-${table}-${Math.random().toString(36).slice(2, 7)}`);
    const timer = setTimeout(() => {
      void sb.removeChannel(channel);
      resolve({ table, status: 'timeout' });
    }, 5000);
    channel
      .on('postgres_changes', { event: '*', schema: 'public', table }, () => undefined)
      .subscribe((status, err) => {
        if (status === 'SUBSCRIBED' || status === 'CHANNEL_ERROR' || status === 'TIMED_OUT') {
          clearTimeout(timer);
          void sb.removeChannel(channel);
          resolve({ table, status, err: err?.message ?? null });
        }
      });
  });
}

const report = { host: new URL(url).host, checks: {} };

{
  const { data, error } = await sb.auth.signInAnonymously();
  report.checks.anonymous_auth = error
    ? { ok: false, msg: error.message }
    : { ok: true, uid_prefix: data.user?.id?.slice(0, 8) };
}

const requiredTables = [
  'categories',
  'category_items',
  'rooms',
  'room_players',
  'rounds',
  'category_nominations',
  'category_votes',
  'player_round_states',
  'draft_picks',
  'room_reactions',
  'draft_votes',
  'round_scores',
  'auctions',
  'auction_bids',
  'auction_passes',
];
report.checks.tables = {};
for (const t of requiredTables) {
  report.checks.tables[t] = await tableCount(t);
}

{
  const { data: cats, error } = await sb
    .from('categories')
    .select('id,slug,is_active')
    .eq('is_active', true)
    .order('sort_order');
  const { count: itemCount, error: itemErr } = await sb
    .from('category_items')
    .select('*', { count: 'exact', head: true })
    .eq('is_active', true);

  // Per-category queries avoid PostgREST's default 1000-row cap on a single select.
  const perCategory = [];
  for (const c of cats ?? []) {
    const { data: prices, error: priceErr } = await sb
      .from('category_items')
      .select('price')
      .eq('category_id', c.id)
      .eq('is_active', true);
    if (priceErr) {
      perCategory.push({ slug: c.slug, items: 0, min5: null, playable: false, error: priceErr.message });
      continue;
    }
    const sorted = (prices ?? []).map((p) => p.price).sort((a, b) => a - b);
    const min5 = sorted.length >= 5 ? sorted.slice(0, 5).reduce((s, p) => s + p, 0) : null;
    perCategory.push({
      slug: c.slug,
      items: sorted.length,
      min5,
      playable: min5 !== null && min5 <= 20,
    });
  }

  report.checks.catalog = {
    categories_ok: !error,
    items_ok: !itemErr,
    category_count: cats?.length ?? 0,
    item_count: itemCount ?? 0,
    playable_categories: perCategory.filter((c) => c.playable).length,
    unplayable: perCategory.filter((c) => !c.playable),
    per_category: perCategory,
  };
}

report.checks.rpc = {
  // Invalid max_players proves the RPC exists without inserting a room.
  create_room: await probeRpc('create_room', {
    p_display_name: 'Probe',
    p_avatar: '🎮',
    p_color_theme: 'lime',
    p_max_players: 1,
    p_total_rounds: 3,
    p_draft_timer_seconds: 60,
    p_category_selection_mode: 'wheel_of_brainrot',
    p_brainrot_intensity: 'cooked',
    p_is_public: false,
    p_mystery_slice_enabled: true,
    p_wheel_mode: 'fair_chaos',
  }),
  join_room: await probeRpc('join_room', {
    p_code: 'ZZZZZZ',
    p_display_name: 'ProbeGuest',
    p_avatar: '🔥',
    p_color_theme: 'grape',
  }),
  get_round_state: await probeRpc('get_round_state', {
    p_room_id: '00000000-0000-0000-0000-000000000000',
  }),
  begin_drafting: await probeRpc('begin_drafting', {
    p_round_id: '00000000-0000-0000-0000-000000000000',
  }),
  get_draft_state: await probeRpc('get_draft_state', {
    p_round_id: '00000000-0000-0000-0000-000000000000',
  }),
  draft_action: await probeRpc('draft_action', {
    p_round_id: '00000000-0000-0000-0000-000000000000',
    p_action: 'skip',
    p_client_action_id: 'probe',
  }),
  finalize_draft_timeouts: await probeRpc('finalize_draft_timeouts', {
    p_round_id: '00000000-0000-0000-0000-000000000000',
  }),
  nominate_category: await probeRpc('nominate_category', {
    p_round_id: '00000000-0000-0000-0000-000000000000',
    p_category_slug: 'snacks',
  }),
  spin_wheel: await probeRpc('spin_wheel', {
    p_round_id: '00000000-0000-0000-0000-000000000000',
  }),
  get_post_draft_state: await probeRpc('get_post_draft_state', {
    p_room_id: '00000000-0000-0000-0000-000000000000',
  }),
  begin_draft_voting: await probeRpc('begin_draft_voting', {
    p_round_id: '00000000-0000-0000-0000-000000000000',
  }),
  cast_draft_vote: await probeRpc('cast_draft_vote', {
    p_round_id: '00000000-0000-0000-0000-000000000000',
    p_target_room_player_id: '00000000-0000-0000-0000-000000000000',
  }),
  finalize_draft_votes: await probeRpc('finalize_draft_votes', {
    p_round_id: '00000000-0000-0000-0000-000000000000',
  }),
  start_next_round: await probeRpc('start_next_round', {
    p_room_id: '00000000-0000-0000-0000-000000000000',
  }),
  play_again: await probeRpc('play_again', {
    p_room_id: '00000000-0000-0000-0000-000000000000',
  }),
  get_auction_state: await probeRpc('get_auction_state', {
    p_round_id: '00000000-0000-0000-0000-000000000000',
  }),
  place_auction_bid: await probeRpc('place_auction_bid', {
    p_auction_id: '00000000-0000-0000-0000-000000000000',
    p_amount: 1,
  }),
  pass_auction: await probeRpc('pass_auction', {
    p_auction_id: '00000000-0000-0000-0000-000000000000',
  }),
  finalize_auction: await probeRpc('finalize_auction', {
    p_auction_id: '00000000-0000-0000-0000-000000000000',
  }),
  lock_category_for_auction: await probeRpc('lock_category_for_auction', {
    p_round_id: '00000000-0000-0000-0000-000000000000',
    p_category_slug: 'snacks',
  }),
  begin_auction_wheel: await probeRpc('begin_auction_wheel', {
    p_round_id: '00000000-0000-0000-0000-000000000000',
  }),
  start_auction_round: await probeRpc('start_auction_round', {
    p_round_id: '00000000-0000-0000-0000-000000000000',
  }),
  start_live_auction: await probeRpc('start_live_auction', {
    p_room_id: '00000000-0000-0000-0000-000000000000',
    p_mode: 'random',
    p_category_slug: null,
  }),
  give_auction: await probeRpc('give_auction', {
    p_auction_id: '00000000-0000-0000-0000-000000000000',
    p_target_room_player_id: null,
  }),
  set_auction_preferences: await probeRpc('set_auction_preferences', {
    p_room_id: '00000000-0000-0000-0000-000000000000',
    p_keep_reserve: false,
    p_auction_seconds: 30,
    p_gives_each: 2,
  }),
  arena_rules_version: await probeRpc('arena_rules_version', {}),
  gameplay_rules_version: await probeRpc('gameplay_rules_version', {}),
  pass_rules_version: await probeRpc('pass_rules_version', {}),
  free_pick_rules_version: await probeRpc('free_pick_rules_version', {}),
  image_rules_version: await probeRpc('image_rules_version', {}),
  image_management_rules_version: await probeRpc('image_management_rules_version', {}),
  image_manager_rules_version: await probeRpc('image_manager_rules_version', {}),
  polish_rules_version: await probeRpc('polish_rules_version', {}),
  get_game_recap_share: await probeRpc('get_game_recap_share', { p_token: 'missing' }),
  create_game_recap_share: await probeRpc('create_game_recap_share', {
    p_round_id: '00000000-0000-0000-0000-000000000000',
    p_payload: {},
  }),
  audit_free_pick_price_anomalies: await probeRpc('audit_free_pick_price_anomalies', {}),
};

// RLS: direct writes must fail
report.checks.rls = {};
for (const t of ['rooms', 'category_items', 'draft_picks', 'player_round_states']) {
  const { error } = await sb.from(t).insert({});
  report.checks.rls[`${t}_direct_insert_blocked`] = Boolean(error);
}

const realtimeTables = [
  'rooms',
  'room_players',
  'rounds',
  'category_nominations',
  'category_votes',
  'player_round_states',
  'draft_picks',
  'room_reactions',
  'draft_votes',
  'round_scores',
  'auctions',
  'auction_bids',
  'auction_passes',
];
report.checks.realtime = {};
for (const t of realtimeTables) {
  report.checks.realtime[t] = await subscribeTable(t);
}

const anonOk = report.checks.anonymous_auth.ok;
const seeded = (report.checks.catalog.item_count ?? 0) >= 100;
const playable =
  report.checks.catalog.playable_categories === report.checks.catalog.category_count &&
  report.checks.catalog.category_count >= 20;
const m2 = report.checks.rpc.create_room.exists;
const m3 = report.checks.rpc.get_round_state.exists && report.checks.rpc.spin_wheel.exists;
const m4 = report.checks.rpc.get_draft_state.exists && report.checks.rpc.draft_action.exists;
const m5 =
  report.checks.rpc.get_post_draft_state.exists &&
  report.checks.rpc.cast_draft_vote.exists &&
  report.checks.rpc.finalize_draft_votes.exists &&
  report.checks.rpc.start_next_round.exists &&
  report.checks.rpc.play_again.exists &&
  report.checks.tables.draft_votes?.ok &&
  report.checks.tables.round_scores?.ok;
const auction =
  report.checks.rpc.get_auction_state.exists &&
  report.checks.rpc.place_auction_bid.exists &&
  report.checks.rpc.pass_auction.exists &&
  report.checks.rpc.finalize_auction.exists &&
  report.checks.rpc.lock_category_for_auction.exists &&
  report.checks.tables.auctions?.ok &&
  report.checks.tables.auction_bids?.ok &&
  report.checks.tables.auction_passes?.ok;
const simplifyStart = Boolean(report.checks.rpc.start_live_auction?.exists);
const v21 =
  Boolean(report.checks.rpc.give_auction?.exists) &&
  Boolean(report.checks.rpc.set_auction_preferences?.exists);
const giveMsg = String(report.checks.rpc.give_auction?.msg ?? '');
const v22 = /GIVE_DISABLED/i.test(giveMsg);
report.checks.arena_v22 = {
  give_disabled: v22,
  msg: giveMsg.slice(0, 120) || null,
};
const versionProbe = report.checks.rpc.arena_rules_version;
const versionRaw = String(versionProbe?.raw ?? versionProbe?.msg ?? '');
const versionData = String(versionProbe?.data ?? '');
const versionOk = (s) => /v2\.(4|6|7|9)|v3\.0/i.test(String(s ?? ''));
const v24 =
  Boolean(versionProbe?.exists) &&
  (versionOk(versionRaw) || versionOk(versionData));
report.checks.arena_v24 = {
  ready: v24,
  version: (versionProbe?.data ?? versionRaw.slice(0, 40)) || null,
};
const gameplayProbe = report.checks.rpc.gameplay_rules_version;
const gameplayData = String(gameplayProbe?.data ?? gameplayProbe?.msg ?? '');
const v26 =
  Boolean(gameplayProbe?.exists) &&
  (versionOk(gameplayData) || versionOk(versionData));
report.checks.gameplay_v26 = {
  ready: v26,
  version: (gameplayProbe?.data ?? versionProbe?.data ?? gameplayData.slice(0, 40)) || null,
};
const passProbe = report.checks.rpc.pass_rules_version;
const passData = String(passProbe?.data ?? passProbe?.msg ?? '');
const v27 =
  Boolean(passProbe?.exists || gameplayProbe?.exists) &&
  (versionOk(passData) || versionOk(gameplayData) || versionOk(versionData));
report.checks.pass_v27 = {
  ready: v27,
  version:
    (passProbe?.data ?? gameplayProbe?.data ?? versionProbe?.data ?? passData.slice(0, 40)) ||
    null,
};
const freePickProbe = report.checks.rpc.free_pick_rules_version;
const freePickData = String(freePickProbe?.data ?? freePickProbe?.msg ?? '');
const v29 =
  Boolean(freePickProbe?.exists) &&
  (/v2\.9|v3\.0/i.test(freePickData) ||
    /v2\.9|v3\.0/i.test(gameplayData) ||
    /v2\.9|v3\.0/i.test(versionData));
report.checks.free_pick_v29 = {
  ready: v29,
  version: (freePickProbe?.data ?? gameplayProbe?.data ?? freePickData.slice(0, 40)) || null,
  recap_get_exists: Boolean(report.checks.rpc.get_game_recap_share?.exists),
};
const imageProbe = report.checks.rpc.image_rules_version;
const imageData = String(imageProbe?.data ?? imageProbe?.msg ?? '');
const v30 = Boolean(imageProbe?.exists) && /v3\.0|v3\.1/i.test(imageData);
report.checks.image_v30 = {
  ready: v30,
  version: (imageProbe?.data ?? imageData.slice(0, 40)) || null,
};
const polishProbe = report.checks.rpc.polish_rules_version;
const polishData = String(polishProbe?.data ?? polishProbe?.msg ?? '');
const v31 = Boolean(polishProbe?.exists) && /v3\.1/i.test(polishData);
report.checks.polish_v31 = {
  ready: v31,
  version: (polishProbe?.data ?? polishData.slice(0, 40)) || null,
};
const realtimeOk = realtimeTables.every((t) => report.checks.realtime[t]?.status === 'SUBSCRIBED');
const rlsOk = Object.values(report.checks.rls).every(Boolean);

report.ready_for_live_auction = Boolean(
  anonOk && seeded && playable && m2 && m3 && m5 && auction && simplifyStart && v21 && realtimeOk && rlsOk,
);
report.ready_for_live_two_player = report.ready_for_live_auction;
report.ready_for_arena_v22 = Boolean(report.ready_for_live_auction && v22);
report.ready_for_arena_v24 = Boolean(report.ready_for_arena_v22 && v24);
report.ready_for_gameplay_v26 = Boolean(report.ready_for_arena_v24 && v26);
report.ready_for_pass_v27 = Boolean(report.ready_for_gameplay_v26 && v27);
report.ready_for_free_pick_v29 = Boolean(report.ready_for_pass_v27 && v29);
report.ready_for_image_v30 = Boolean(report.ready_for_free_pick_v29 && v30);
report.ready_for_polish_v31 = Boolean(report.ready_for_image_v30 && v31);
const imgMgmtProbe = report.checks.rpc.image_management_rules_version;
const imgMgmtData = String(imgMgmtProbe?.data ?? imgMgmtProbe?.msg ?? '');
const vImgMgmt = Boolean(imgMgmtProbe?.exists) && /v1\.[01]/i.test(imgMgmtData);
report.checks.image_management_v1 = {
  ready: vImgMgmt,
  version: (imgMgmtProbe?.data ?? imgMgmtData.slice(0, 40)) || null,
};
report.ready_for_image_management_v1 = Boolean(report.ready_for_polish_v31 && vImgMgmt);
const imgMgrV2Probe = report.checks.rpc.image_manager_rules_version;
const imgMgrV2Data = String(imgMgrV2Probe?.data ?? imgMgrV2Probe?.msg ?? '');
const vImgMgrV2 = Boolean(imgMgrV2Probe?.exists) && /v2\.[0123]/i.test(imgMgrV2Data);
report.checks.image_manager_v2 = { ready: vImgMgrV2, version: imgMgrV2Probe?.data ?? null };
report.summary = {
  anonOk,
  seeded,
  playable,
  m2,
  m3,
  m4,
  m5,
  auction,
  simplifyStart,
  v21,
  v22,
  v24,
  v26,
  v27,
  v29,
  v30,
  v31,
  image_management_v1: vImgMgmt,
  realtimeOk,
  rlsOk,
  categories: report.checks.catalog.category_count,
  items: report.checks.catalog.item_count,
  playable_categories: report.checks.catalog.playable_categories,
};

report.next_steps = [];
if (!anonOk) report.next_steps.push('Enable Anonymous Sign-Ins in Supabase Auth → Providers');
if (!m2) report.next_steps.push('Apply 20261127120000_create_multiplayer_rooms.sql');
if (!m3) report.next_steps.push('Apply 20261127133000_category_selection_and_wheel.sql');
if (!m4) report.next_steps.push('Apply 20261127140000_draft_gameplay.sql');
if (!m5) {
  report.next_steps.push(
    'Apply Milestone 5 SQL: supabase/migrations/20261127150000_reveal_voting_scoring.sql (then optionally scripts/enable_realtime.sql).',
  );
}
if (!auction) {
  report.next_steps.push(
    'Apply live auction SQL: scripts/SETUP_LIVE_AUCTION.sql (or supabase/migrations/20261127160000_live_auction.sql) in the Supabase SQL Editor.',
  );
}
if (!simplifyStart) {
  report.next_steps.push(
    'Apply simplify-start SQL: scripts/SETUP_SIMPLIFY_START.sql (or supabase/migrations/20261202090000_simplify_start_game.sql).',
  );
}
if (!v21) {
  report.next_steps.push(
    'Apply V2.1 SQL: scripts/SETUP_V2_1_AUCTION_RULES.sql (or supabase/migrations/20261202150000_v21_auction_rules.sql).',
  );
}
if (!v22) {
  report.next_steps.push(
    'Apply Arena V2.2 SQL: scripts/SETUP_ARENA_V2_2.sql then scripts/UPDATE_CATEGORY_IMAGES_V2_2.sql. Production merge waits on this.',
  );
}
if (!v24) {
  report.next_steps.push(
    'Apply Arena V2.4 SQL: scripts/SETUP_ARENA_V2_4.sql (lobby replay + 30s bid timer). Production merge waits on this.',
  );
}
if (!v26) {
  report.next_steps.push(
    'Apply Gameplay Stability V2.6 SQL: scripts/SETUP_GAMEPLAY_STABILITY_V2_6.sql (budget + self-voting + family capacity). Production merge waits on this.',
  );
}
if (!v27) {
  report.next_steps.push(
    'Apply Pass System V2.7 SQL: scripts/SETUP_PASS_SYSTEM_V2_7.sql (or supabase/migrations/20261203160000_pass_system_v27.sql). Protected skips replace force-allocate-on-all-pass.',
  );
}
if (!v30) {
  report.next_steps.push(
    'Apply Image Reliability V3.0 SQL: scripts/UPDATE_CATALOG_IMAGES_V3_0.sql then scripts/SETUP_IMAGE_RELIABILITY_V3_0.sql. Production merge waits on this.',
  );
}
if (!v31) {
  report.next_steps.push(
    'Apply Final Polish V3.1 SQL: scripts/UPDATE_FOOD_IMAGES_V3_1.sql then scripts/SETUP_FINAL_POLISH.sql. Production merge waits on this.',
  );
}
if (!vImgMgmt) {
  report.next_steps.push(
    'Apply Image Management SQL: scripts/SETUP_IMAGE_MANAGEMENT.sql, then VITE_IMAGE_ADMIN_ENABLED=true for /admin/images (admin token optional).',
  );
}
if (!vImgMgrV2) {
  report.next_steps.push(
    'Apply Image Manager V2 SQL: scripts/SETUP_IMAGE_MANAGER_V2.sql (review queue, undo, bulk approve, storage grants).',
  );
}
if (vImgMgrV2 && !/v2\.[12]/i.test(imgMgrV2Data)) {
  report.next_steps.push(
    'Apply Image Manager V2.1 SQL: scripts/SETUP_IMAGE_MANAGER_V2_1.sql (full queue count + pagination).',
  );
}
if (vImgMgrV2 && /v2\.[12]/i.test(imgMgrV2Data) && !/v2\.2/i.test(imgMgrV2Data)) {
  report.next_steps.push(
    'Apply Image Manager V2.2 SQL: scripts/SETUP_IMAGE_MANAGER_V2_2.sql (catalog filters, counts, status).',
  );
}
if (vImgMgrV2 && /v2\.2/i.test(imgMgrV2Data) && !/v2\.3/i.test(imgMgrV2Data)) {
  report.next_steps.push(
    'Apply Catalog Manager V2.3 SQL: scripts/SETUP_CATALOG_MANAGER_V2_3.sql (add/edit items, Childhood Crushes revamp).',
  );
}
if (!seeded || !playable) {
  report.next_steps.push(
    'category_items is empty — run scripts/SETUP_SEED_AND_REALTIME.sql in SQL Editor, then npm run seed:push (or seed_part2.sql / scripts/seed_items/*.sql).',
  );
}
if (!realtimeOk) {
  report.next_steps.push(
    'Enable Realtime: run scripts/enable_realtime.sql (also sets REPLICA IDENTITY FULL)',
  );
}
if (!rlsOk) report.next_steps.push('RLS direct inserts were not blocked — review grants/policies');

report.notes = [
  'Channel SUBSCRIBED does not prove tables are in supabase_realtime publication. If lobby/draft UI lags, run scripts/enable_realtime.sql.',
  'App includes 3s polling fallbacks so lobbies still sync when Realtime events are missing.',
];

console.log(JSON.stringify(report, null, 2));
const expect = process.argv.find((a) => a.startsWith('--expect='))?.split('=')[1];
const gate = expect ? Boolean(report[expect]) : Boolean(report.ready_for_live_two_player);
process.exit(gate ? 0 : 2);
