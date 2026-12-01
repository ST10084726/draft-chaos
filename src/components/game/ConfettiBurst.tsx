import { useEffect, useState } from 'react';

const COLORS = ['#B8F02A', '#9333FF', '#FF2D8A', '#F7FFE6', '#AC66FF', '#D0FB5C'];

interface Particle {
  id: number;
  left: number;
  delay: number;
  duration: number;
  color: string;
  size: number;
  rotate: number;
}

export function ConfettiBurst({ active = true }: { active?: boolean }) {
  const [parts, setParts] = useState<Particle[]>([]);

  useEffect(() => {
    if (!active) {
      setParts([]);
      return;
    }
    setParts(
      Array.from({ length: 36 }, (_, i) => ({
        id: i,
        left: Math.random() * 100,
        delay: Math.random() * 0.6,
        duration: 1.8 + Math.random() * 1.4,
        color: COLORS[i % COLORS.length],
        size: 6 + Math.random() * 10,
        rotate: Math.random() * 360,
      })),
    );
  }, [active]);

  if (!active || parts.length === 0) return null;

  return (
    <div className="pointer-events-none absolute inset-0 overflow-hidden" aria-hidden>
      {parts.map((p) => (
        <span
          key={p.id}
          className="absolute top-0 animate-[confetti-fall_2.4s_ease-out_forwards]"
          style={{
            left: `${p.left}%`,
            width: p.size,
            height: p.size * 1.4,
            background: p.color,
            borderRadius: 2,
            animationDelay: `${p.delay}s`,
            animationDuration: `${p.duration}s`,
            transform: `rotate(${p.rotate}deg)`,
          }}
        />
      ))}
      <style>{`
        @keyframes confetti-fall {
          0% { transform: translateY(-10%) rotate(0deg); opacity: 1; }
          100% { transform: translateY(110vh) rotate(540deg); opacity: 0; }
        }
      `}</style>
    </div>
  );
}
