export type CommentaryMode = 'off' | 'classic' | 'ragebait';

const KEY = 'draft-chaos-commentary-mode-v1';

export function loadCommentaryMode(): CommentaryMode {
  if (typeof window === 'undefined') return 'classic';
  try {
    const v = localStorage.getItem(KEY);
    if (v === 'off' || v === 'classic' || v === 'ragebait') return v;
  } catch {
    /* ignore */
  }
  return 'classic';
}

export function saveCommentaryMode(mode: CommentaryMode) {
  try {
    localStorage.setItem(KEY, mode);
  } catch {
    /* ignore */
  }
}
