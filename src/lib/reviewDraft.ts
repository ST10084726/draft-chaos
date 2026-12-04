/** Per-item unsaved replacement URL/file — survives validation and parent refresh. */
export type ItemReviewDraft = {
  replaceUrl: string;
  candidateUrl: string | null;
};

export function createReviewDraftStore() {
  const map = new Map<string, ItemReviewDraft>();
  return {
    get(itemId: string): ItemReviewDraft {
      return map.get(itemId) ?? { replaceUrl: '', candidateUrl: null };
    },
    setUrl(itemId: string, replaceUrl: string) {
      const prev = map.get(itemId) ?? { replaceUrl: '', candidateUrl: null };
      map.set(itemId, { ...prev, replaceUrl });
    },
    setCandidate(itemId: string, url: string) {
      const prev = map.get(itemId) ?? { replaceUrl: '', candidateUrl: null };
      map.set(itemId, { ...prev, replaceUrl: url, candidateUrl: url });
    },
    clear(itemId: string) {
      map.delete(itemId);
    },
    isDirty(itemId: string): boolean {
      const d = map.get(itemId);
      return Boolean(d?.replaceUrl?.trim());
    },
  };
}

export type ReviewDraftStore = ReturnType<typeof createReviewDraftStore>;