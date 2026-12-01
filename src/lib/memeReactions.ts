export type MemeTrigger =
  | 'expensive_buy'
  | 'cheap_buy'
  | 'multi_skip'
  | 'low_budget'
  | 'five_picks'
  | 'exact_20'
  | 'money_left'
  | 'round_win'
  | 'round_loss'
  | 'round_tie'
  | 'session_win'
  | 'wheel_spin'
  | 'wheel_done';

const BANK: Record<MemeTrigger, readonly string[]> = {
  expensive_buy: [
    'BRO THINKS HE\'S HIM.',
    'THE BANK ACCOUNT IS COOKED.',
    'NEGATIVE AURA.',
    'FINANCIAL TERRORISM.',
  ],
  cheap_buy: [
    'BUDGET MERCHANT.',
    'FINANCIAL RECOVERY ARC.',
    'W SNIPING.',
    'STEAL OF THE CENTURY.',
  ],
  multi_skip: [
    'SKIP MERCHANT DETECTED.',
    'COMMITMENT ISSUES.',
    'HE IS COOKING… SLOWLY.',
  ],
  low_budget: [
    'THE BANK ACCOUNT IS COOKED.',
    'BUDGET FC MODE.',
    'BRO IS FIGHTING FOR HIS LIFE.',
  ],
  five_picks: [
    'GENERATIONAL MASTERCLASS.',
    'BRO IS COOKING.',
    'LINEUP LOCKED. AURA SECURED.',
  ],
  exact_20: [
    'PERFECT BUDGET. ABSOLUTE CINEMA.',
    'SPENT EVERY DOLLAR LIKE A PSYCHOPATH.',
  ],
  money_left: [
    'LEFT MONEY ON THE TABLE.',
    'FISCALLY RESPONSIBLE… SUS.',
  ],
  round_win: [
    'CERTIFIED CHEF.',
    'ABSOLUTE CINEMA.',
    'GENERATIONAL MASTERCLASS.',
    'LET HIM COOK.',
  ],
  round_loss: [
    'CERTIFIED FRAUD.',
    'BRO IS COOKED.',
    'NEGATIVE AURA.',
  ],
  round_tie: [
    'SHARED AURA. DEMOCRACY IS CONFUSED.',
    'ABSOLUTE CINEMA (DRAW EDITION).',
  ],
  session_win: [
    'SESSION CHAMPION. GENERATIONAL AURA.',
    'BRO IS HIM.',
    'ABSOLUTE CINEMA.',
  ],
  wheel_spin: [
    'LET THE WHEEL COOK.',
    'DEMOCRACY HAS LEFT THE CHAT.',
  ],
  wheel_done: [
    'THE WHEEL HAS BETRAYED US.',
    'GENERATIONAL BRAINROT.',
    'ABSOLUTE CINEMA.',
    'LET THE WHEEL COOK.',
  ],
};

const recent: string[] = [];
const MAX_RECENT = 8;
let lastShownAt = 0;
const MIN_GAP_MS = 1400;

function pickFresh(list: readonly string[]): string {
  const unused = list.filter((m) => !recent.includes(m));
  const pool = unused.length ? unused : [...list];
  const msg = pool[Math.floor(Math.random() * pool.length)];
  recent.push(msg);
  if (recent.length > MAX_RECENT) recent.shift();
  return msg;
}

export function memeFor(trigger: MemeTrigger): string | null {
  const now = Date.now();
  if (now - lastShownAt < MIN_GAP_MS) return null;
  lastShownAt = now;
  return pickFresh(BANK[trigger]);
}

export function forceMeme(trigger: MemeTrigger): string {
  lastShownAt = Date.now();
  return pickFresh(BANK[trigger]);
}

export interface DraftMemeContext {
  price: number;
  budgetAfter: number;
  picksAfter: number;
  skipStreak: number;
  spentTotal: number;
}

export function memeAfterBuy(ctx: DraftMemeContext): string | null {
  if (ctx.picksAfter >= 5) {
    if (ctx.spentTotal === 20) return memeFor('exact_20');
    if (ctx.budgetAfter > 0) return memeFor('money_left') ?? memeFor('five_picks');
    return memeFor('five_picks');
  }
  if (ctx.price >= 8) return memeFor('expensive_buy');
  if (ctx.price <= 2) return memeFor('cheap_buy');
  if (ctx.budgetAfter <= 5) return memeFor('low_budget');
  return null;
}

export function memeAfterSkip(skipStreak: number, budgetRemaining: number): string | null {
  if (skipStreak >= 3) return memeFor('multi_skip');
  if (budgetRemaining <= 4) return memeFor('low_budget');
  return null;
}
