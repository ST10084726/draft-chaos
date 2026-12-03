import { useEffect, useState } from 'react';

export function ArenaToast({ message }: { message: string | null }) {
  const [visible, setVisible] = useState(false);
  const [text, setText] = useState<string | null>(null);

  useEffect(() => {
    if (!message) return;
    setText(message);
    setVisible(true);
    const id = window.setTimeout(() => setVisible(false), 2200);
    return () => window.clearTimeout(id);
  }, [message]);

  if (!text) return null;

  return (
    <div
      className={`pointer-events-none fixed bottom-6 left-1/2 z-40 -translate-x-1/2 rounded-full border border-[#B9F52C]/35 bg-[#141414]/95 px-4 py-2 text-sm text-[#F5F5F5] shadow-none backdrop-blur transition-all duration-300 motion-reduce:transition-none ${
        visible ? 'translate-y-0 opacity-100' : 'translate-y-2 opacity-0'
      }`}
      role="status"
      aria-live="polite"
    >
      {text}
    </div>
  );
}
