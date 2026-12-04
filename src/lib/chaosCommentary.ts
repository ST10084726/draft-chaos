import type { CommentaryMode } from '@/lib/commentaryPrefs';

export type CommentaryTrigger =
  | 'overspend'
  | 'low_budget'
  | 'win_bid'
  | 'lose_bid'
  | 'bidding_war'
  | 'cheap_buy'
  | 'protected_pass'
  | 'pass_exhausted'
  | 'free_pick'
  | 'skipped'
  | 'timeout'
  | 'squad_locked'
  | 'self_vote'
  | 'win'
  | 'lose'
  | 'draw';

const CLASSIC: Record<CommentaryTrigger, readonly string[]> = {
  overspend: ['BRO THINKS HE\'S HIM.', 'NEGATIVE AURA.', 'FINANCIAL TERRORISM.'],
  low_budget: ['BUDGET FC MODE.', 'BRO IS FIGHTING FOR HIS LIFE.', 'THE BANK ACCOUNT IS COOKED.'],
  win_bid: ['LET HIM COOK.', 'W PICK.', 'ABSOLUTE CINEMA.'],
  lose_bid: ['CERTIFIED FRAUD.', 'BRO IS COOKED.', 'NEGATIVE AURA.'],
  bidding_war: ['BIDDING WAR', 'THEY ARE COOKING EACH OTHER.', 'THIS IS PERSONAL NOW'],
  cheap_buy: ['ABSOLUTE STEAL', 'BUDGET MERCHANT.', 'W SNIPING.'],
  protected_pass: ['SHIELD USED.', 'PROTECTED SKIP.', 'STILL HAS AURA LEFT.'],
  pass_exhausted: ['YOUR FREE TRIAL HAS EXPIRED', 'NO MORE SHIELDS.', 'PROFESSIONAL SPECTATOR'],
  free_pick: ['FREE REAL ESTATE', 'ZERO DOLLARS. MAX AURA.', 'COMPLIMENTARY CHAOS.'],
  skipped: ['NOBODY WANTED THAT', 'SKIPPED INTO THE VOID.', 'THE ROOM SAID NAH.'],
  timeout: ['CLOCK RAN OUT.', 'TIMEOUT MERCHANT.', 'TIME IS UNDEFEATED.'],
  squad_locked: ['SQUAD LOCKED', '5/5 COMPLETE.', 'LINEUP LOCKED. AURA SECURED.'],
  self_vote: ['BRO IS HIS OWN BIGGEST FAN', 'DEMOCRACY INCLUDES SELF.', 'SELF-VOTE ACTIVATED.'],
  win: ['CERTIFIED CHEF.', 'GENERATIONAL MASTERCLASS.', 'BRO IS HIM.'],
  lose: ['GENERATIONAL FUMBLE', 'ALL THAT JUST TO LOSE', 'CERTIFIED FRAUD.'],
  draw: ['SHARED AURA. DEMOCRACY IS CONFUSED.', 'DRAW ARC.', 'ABSOLUTE CINEMA (DRAW).'],
};

const RAGEBAIT: Record<CommentaryTrigger, readonly string[]> = {
  overspend: [
    'BRO IS NOT SURVIVING THIS ECONOMY',
    'GENERATIONAL OVERPAY',
    'IMAGINE PAYING THAT MUCH',
    'ALL THAT MONEY FOR THAT?',
    'FINANCIAL DECISIONS WERE MADE',
    'BRO THINKS HE HAS AN UNLIMITED BUDGET',
    'FINANCIAL LITERACY LEFT THE CHAT',
    'EGO IS MORE EXPENSIVE THAN TALENT',
    'CONGRATULATIONS ON YOUR PROBLEM',
    'THE SELLER WON THAT DEAL',
    'BRO SPENT LIKE IT WAS FAKE MONEY (IT IS)',
    'WALLET SAID LOL',
    'PRICE CHECK: YOUR DIGNITY',
  ],
  low_budget: [
    'YOUR BUDGET HAS LEFT THE CHAT',
    'BRO IS NOT SURVIVING THIS ECONOMY',
    'BRO IS NOW ACCEPTING DONATIONS',
    'FINANCIALLY FINISHED',
    'BUDGET HAS LEFT THE CHAT',
    'THIS IS A WARNING FROM YOUR WALLET',
    'BRO IS ONE PICK AWAY FROM BANKRUPTCY',
    'POVERTY ARC LOADING',
  ],
  win_bid: [
    'UNFORTUNATELY, BRO CAN COOK',
    'HE ACTUALLY HIT THAT',
    'MAIN CHARACTER ENERGY (TEMPORARILY)',
    'OKAY THAT ONE WAS CLEAN',
    'BRO WOKE UP AND CHOSE VIOLENCE',
    'THAT BID HAD AURA',
  ],
  lose_bid: [
    'ALL THAT JUST TO LOSE',
    'GENERATIONAL FUMBLE',
    'BRO FUMBLED THE BAG',
    'SPECTATOR MODE LOADING',
    'OUTBID AND OUTCLASSED',
    'THAT WAS NEVER YOURS',
  ],
  bidding_war: [
    'SOMEONE REVOKE HIS BIDDING PRIVILEGES',
    'THIS SQUAD IS FIGHTING FOR LAST PLACE',
    'THIS IS PERSONAL NOW',
    'THEY ARE FIGHTING FOR A JPEG',
    'EGO WAR IN PROGRESS',
    'SOMEONE CALL A REF',
    'TWO COOKS. ONE PAN.',
    'THE GROUP CHAT IS WATCHING',
    'THE GROUP CHAT WILL NEVER FORGET THIS',
  ],
  cheap_buy: [
    'ROBBERY IN BROAD DAYLIGHT',
    'ABSOLUTE STEAL',
    'THEY LEFT MONEY ON THE TABLE',
    'DISCOUNT ARC COMPLETE',
    'BRO GOT A CLEARANCE PICK',
    'FINANCIAL RECOVERY ARC',
  ],
  protected_pass: [
    'SHIELD TAX PAID',
    'BRO USED A GET-OUT-OF-JAIL CARD',
    'PROTECTION RACKET ACTIVE',
    'SHIELD GO BRRR',
    'PASS WITH HONOUR (BARELY)',
  ],
  pass_exhausted: [
    'YOUR FREE TRIAL HAS EXPIRED',
    'PROFESSIONAL SPECTATOR',
    'NO SHIELDS. NO MERCY.',
    'WELCOME TO HARD MODE',
    'BRO IS DEFENCELESS NOW',
  ],
  free_pick: [
    'COMPLIMENTARY L',
    'FREE REAL ESTATE',
    'THE GAME FORCED THIS ONE',
    'ZERO DOLLARS OF REGRET PENDING',
    'UNWILLING PARTICIPANT OF THE WEEK',
    'FORCED INTO GREATNESS (OR NOT)',
  ],
  skipped: [
    'NOBODY WANTED THAT',
    'THE ROOM COLLECTIVELY SAID NAH',
    'ITEM BANISHED',
    'SKIPPED LIKE A BAD PODCAST',
    'UNANIMOUS DISINTEREST',
    'EVEN THE NPCS SAID NO',
  ],
  timeout: [
    'CLOCK SAID ENOUGH',
    'TIMEOUT MERCHANT DETECTED',
    'TIME > YOUR STRATEGY',
    'AFK TAX COLLECTED',
  ],
  squad_locked: [
    'BRO THINKS HE IS BUILDING THE AVENGERS',
    'SQUAD LOCKED. JUDGEMENT DAY SOON.',
    '5/5 AND STILL QUESTIONABLE',
    'LINEUP SUBMITTED TO THE COURT OF PUBLIC OPINION',
    'NO MORE EDITS. LIVE WITH IT.',
    'SQUAD COMPLETE. CHAOS IMMINENT.',
  ],
  self_vote: [
    'BRO IS HIS OWN BIGGEST FAN',
    'SELF-VOTE. NO SHAME. MAYBE.',
    'INTERNAL VALIDATION COMPLETE',
    'DEMOCRACY INCLUDES NARCISSISM',
  ],
  win: [
    'UNFORTUNATELY, BRO CAN COOK',
    'CERTIFIED CHEF. UNFORTUNATELY.',
    'THE PEOPLE HAVE SPOKEN (FOR YOU??)',
    'WINNER WINNER… BUDGET DINNER',
    'AURA RESTORED',
  ],
  lose: [
    'ALL THAT JUST TO LOSE',
    'GENERATIONAL FUMBLE',
    'CONGRATULATIONS ON YOUR PROBLEM',
    'THE GROUP CHAT WILL REMEMBER THIS',
    'L + RATIO + NO BUDGET',
    'PACK IT UP',
  ],
  draw: [
    'NOBODY WON. EVERYBODY LOST.',
    'DRAW. DEMOCRACY IS CONFUSED.',
    'SHARED L ENERGY',
    'TIE BREAKER: WHO LOOKS MORE COOKED',
  ],
};

const recent: string[] = [];
const MAX_RECENT = 12;
const lastByTrigger = new Map<CommentaryTrigger, number>();
const COOLDOWN_MS = 2200;

function pick(list: readonly string[]): string {
  const unused = list.filter((m) => !recent.includes(m));
  const pool = unused.length ? unused : [...list];
  const msg = pool[Math.floor(Math.random() * pool.length)]!;
  recent.push(msg);
  if (recent.length > MAX_RECENT) recent.shift();
  return msg;
}

/** Count captions for tests / coverage reporting. */
export function commentaryBankSize(): { classic: number; ragebait: number } {
  const sum = (bank: Record<CommentaryTrigger, readonly string[]>) =>
    Object.values(bank).reduce((n, arr) => n + arr.length, 0);
  return { classic: sum(CLASSIC), ragebait: sum(RAGEBAIT) };
}

/**
 * Authoritative-event captions. Returns null when mode is off,
 * cooldown active, or the trigger is invalid for the event context.
 */
export function commentaryFor(
  mode: CommentaryMode,
  trigger: CommentaryTrigger,
  context?: { price?: number; isFree?: boolean; isDraw?: boolean },
): string | null {
  if (mode === 'off') return null;

  // Guardrails against wrong captions
  if (trigger === 'overspend' && (context?.isFree || (context?.price ?? 99) === 0)) return null;
  if (trigger === 'lose' && context?.isDraw) return null;
  if (trigger === 'win' && context?.isDraw) return null;

  const now = Date.now();
  const last = lastByTrigger.get(trigger) ?? 0;
  if (now - last < COOLDOWN_MS) return null;
  lastByTrigger.set(trigger, now);

  const bank = mode === 'ragebait' ? RAGEBAIT : CLASSIC;
  return pick(bank[trigger]);
}
