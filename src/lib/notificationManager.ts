/**
 * Central temporary notification manager for Arena commentary (V3.0).
 * Presentation-only — never delays gameplay RPCs.
 */

export type NotificationType =
  | 'bid_accepted'
  | 'item_skipped'
  | 'item_sold'
  | 'free_pick'
  | 'protected_pass'
  | 'bidding_war'
  | 'ragebait'
  | 'reaction'
  | 'squad_complete'
  | 'generic';

export interface GameNotification {
  id: string;
  type: NotificationType;
  message: string;
  priority: number;
  createdAt: number;
  expiresAt: number;
  roomId?: string | null;
  roundId?: string | null;
  auctionId?: string | null;
  eventKey?: string | null;
}

/** Suggested display durations (ms). */
export const NOTIFICATION_TTL: Record<NotificationType, number> = {
  bid_accepted: 1000,
  item_skipped: 1500,
  item_sold: 2000,
  free_pick: 2000,
  protected_pass: 1500,
  bidding_war: 2000,
  ragebait: 2500,
  reaction: 1500,
  squad_complete: 2500,
  generic: 2000,
};

const PRIORITY: Record<NotificationType, number> = {
  squad_complete: 100,
  item_sold: 90,
  free_pick: 85,
  item_skipped: 80,
  protected_pass: 70,
  bid_accepted: 60,
  bidding_war: 50,
  ragebait: 40,
  reaction: 30,
  generic: 20,
};

export function createNotification(options: {
  type: NotificationType;
  message: string;
  roomId?: string | null;
  roundId?: string | null;
  auctionId?: string | null;
  eventKey?: string | null;
  now?: number;
  ttlMs?: number;
}): GameNotification {
  const now = options.now ?? Date.now();
  const ttl = options.ttlMs ?? NOTIFICATION_TTL[options.type];
  return {
    id: `${options.type}:${options.eventKey ?? now}:${Math.random().toString(36).slice(2, 8)}`,
    type: options.type,
    message: options.message,
    priority: PRIORITY[options.type],
    createdAt: now,
    expiresAt: now + ttl,
    roomId: options.roomId,
    roundId: options.roundId,
    auctionId: options.auctionId,
    eventKey: options.eventKey,
  };
}

export function pruneExpired(list: GameNotification[], now = Date.now()): GameNotification[] {
  return list.filter((n) => n.expiresAt > now);
}

/** Drop notifications tied to a previous auction/round. */
export function clearScope(
  list: GameNotification[],
  scope: { auctionId?: string | null; roundId?: string | null },
): GameNotification[] {
  return list.filter((n) => {
    if (scope.auctionId && n.auctionId && n.auctionId !== scope.auctionId) return false;
    if (scope.roundId && n.roundId && n.roundId !== scope.roundId) return false;
    return true;
  });
}

/** Keep highest-priority active message only (one primary commentary). */
export function primaryNotification(list: GameNotification[], now = Date.now()): GameNotification | null {
  const active = pruneExpired(list, now).sort(
    (a, b) => b.priority - a.priority || b.createdAt - a.createdAt,
  );
  return active[0] ?? null;
}

export function upsertNotification(
  list: GameNotification[],
  next: GameNotification,
  now = Date.now(),
): GameNotification[] {
  const pruned = pruneExpired(list, now);
  // Deduplicate by eventKey when present
  const filtered = next.eventKey
    ? pruned.filter((n) => n.eventKey !== next.eventKey)
    : pruned;
  return [...filtered, next];
}
