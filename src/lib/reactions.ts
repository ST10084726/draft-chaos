export const HERO_MESSAGES = [
  'Bro thinks he\'s cooking.',
  'Generational ball knowledge required.',
  'Financial decisions were made.',
  'Certified unemployment activity.',
  'Friendship ending simulator.',
  'Your budget has left the chat.',
  'This draft is criminal.',
  'Absolute cinema.',
] as const;

export const VOTING_MESSAGES = [
  'Democracy is cooking.',
  'This group cannot be trusted.',
  'The people have spoken.',
  'Extremely questionable decision.',
  'We are officially cooked.',
] as const;

export const BAD_BUY_REACTIONS = [
  'Bro is NOT cooking.',
  'Negative aura.',
  'Financial terrorism.',
  'What is this brother doing?',
  'Generational bottle job.',
] as const;

export const GOOD_BUY_REACTIONS = [
  'Let him cook.',
  'W pick.',
  'Elite ball knowledge.',
  'Unlimited aura.',
  'Absolute cinema.',
] as const;

export const LOW_MONEY_REACTIONS = [
  'Budget FC.',
  'Financial recovery arc.',
  'Bro is fighting for his life.',
  'The bank account is cooked.',
] as const;

export const GAME_REACTIONS = [
  { id: 'fire', emoji: '🔥', label: 'Fire' },
  { id: 'laugh', emoji: '😂', label: 'Laugh' },
  { id: 'skull', emoji: '💀', label: 'Skull' },
  { id: 'shock', emoji: '😱', label: 'Shock' },
  { id: 'clown', emoji: '🤡', label: 'Clown' },
  { id: 'crying', emoji: '😭', label: 'Crying' },
  { id: 'w', emoji: 'W', label: 'W' },
  { id: 'l', emoji: 'L', label: 'L' },
  { id: 'aura-up', emoji: '⬆️', label: 'Aura +1000' },
  { id: 'aura-down', emoji: '⬇️', label: 'Aura -1000' },
  { id: 'cooked', emoji: '🍳', label: 'Cooked' },
] as const;

/** Compact Arena reaction strip — rate-limited in the host RPC. */
export const ARENA_REACTIONS = GAME_REACTIONS.filter((r) =>
  ['fire', 'laugh', 'skull', 'shock'].includes(r.id),
);

export const DRAFT_TITLES = [
  'Certified Chef',
  'Budget Merchant',
  'Generational Disaster',
  'Aura Farming FC',
  'Financially Unstable',
  'Professional Yapper',
  'The Fraud',
  'Ball Knowledge Merchant',
  'Masterclass Merchant',
] as const;

export function pickOne<T>(list: readonly T[]): T {
  return list[Math.floor(Math.random() * list.length)];
}
