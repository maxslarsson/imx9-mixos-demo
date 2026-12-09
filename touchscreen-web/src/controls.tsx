import type { CSSProperties, PointerEvent, ReactNode } from 'react';
import { dispatch, getToggle, useApp, type AppState, type Toggle } from './store';

export function Card({ top, height, align = 'start', center, children }: { top: number; height: number; align?: 'start' | 'middle'; center?: boolean; children: ReactNode }) {
  const cls = `card glass-card${align === 'middle' ? ' card-middle' : ''}${center ? ' card-center' : ''}`;
  return (
    <section className={cls} style={{ top, height }}>
      {children}
    </section>
  );
}

export const Label = ({ children }: { children: ReactNode }) => <div className="label">{children}</div>;
export const Big = ({ children }: { children: ReactNode }) => <div className="big num">{children}</div>;

export function Segmented({ toggle }: { toggle: Toggle }) {
  const on = useApp((s) => getToggle(s, toggle));
  const set = (value: boolean) => dispatch({ type: 'toggle', toggle, value });
  return (
    <div className="seg" data-on={on}>
      <div className="seg-pill" />
      <button className="seg-opt" aria-pressed={on} onClick={() => set(true)}>
        On
      </button>
      <button className="seg-opt" aria-pressed={!on} onClick={() => set(false)}>
        Off
      </button>
    </div>
  );
}

export function DotMeter({ pct }: { pct: number }) {
  const filled = Math.round(pct / 10);
  return (
    <div className="dots" aria-label={`${pct}%`}>
      {Array.from({ length: 10 }, (_, i) => (
        <span key={i} className={i < filled ? 'dot dot-on' : 'dot'} />
      ))}
    </div>
  );
}

function dragTo(set: (v: number) => void) {
  const apply = (e: PointerEvent<HTMLDivElement>) => {
    const r = e.currentTarget.getBoundingClientRect();
    set(Math.min(1, Math.max(0, (e.clientX - r.left) / r.width)));
  };
  return {
    onPointerDown: (e: PointerEvent<HTMLDivElement>) => {
      e.currentTarget.setPointerCapture(e.pointerId);
      apply(e);
    },
    onPointerMove: (e: PointerEvent<HTMLDivElement>) => {
      if (e.currentTarget.hasPointerCapture(e.pointerId)) apply(e);
    },
  };
}

type Room = keyof AppState['lights'];

export function BrightnessBar({ room }: { room: Room }) {
  const { on, brightness } = useApp((s) => s.lights[room]);
  return (
    <div className="track-hit" {...dragTo((value) => dispatch({ type: 'light', room, field: 'brightness', value }))}>
      <div className="brightness">
        <div className="brightness-fill" data-on={on} style={{ width: `${brightness * 100}%` }} />
      </div>
    </div>
  );
}

export function ColorSlider({ room }: { room: Room }) {
  const color = useApp((s) => s.lights[room].color);
  return (
    <div className="track-hit" {...dragTo((value) => dispatch({ type: 'light', room, field: 'color', value }))}>
      <div className="color-track">
        <div className="color-knob" style={{ '--x': color } as CSSProperties} />
      </div>
    </div>
  );
}

export function RowPill({ top, label, value }: { top: number; label: string; value: ReactNode }) {
  return (
    <div className="row-pill glass-card" style={{ top }}>
      <span className="row-label">{label}</span>
      <span className="row-value num">{value}</span>
    </div>
  );
}

export function InkButton({ children, onClick, style }: { children: ReactNode; onClick?: () => void; style?: CSSProperties }) {
  return (
    <button className="ink-button" onClick={onClick} style={style}>
      {children}
    </button>
  );
}
