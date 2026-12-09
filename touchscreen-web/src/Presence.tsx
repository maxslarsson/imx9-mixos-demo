import { useState, type ReactNode } from 'react';

interface Item<K> {
  k: K;
  id: number;
  cls: string;
  leaving: boolean;
}

let nextId = 0;

// Keeps a leaving child mounted until its leave animation ends.
export function Presence<K extends string>({
  k,
  classes,
  className,
  children,
}: {
  k: K | null;
  classes: (from: K | null, to: K | null) => { enter: string; leave: string };
  className: string;
  children: (k: K) => ReactNode;
}) {
  const [prev, setPrev] = useState(k);
  const [items, setItems] = useState<Item<K>[]>(() => (k === null ? [] : [{ k, id: nextId++, cls: '', leaving: false }]));

  if (k !== prev) {
    const { enter, leave } = classes(prev, k);
    const next = items.map((i) => (i.leaving ? i : { ...i, cls: leave, leaving: true }));
    if (k !== null) next.push({ k, id: nextId++, cls: enter, leaving: false });
    setPrev(k);
    setItems(next);
  }

  return (
    <>
      {items.map((i) => (
        <div
          key={i.id}
          className={`${className} ${i.cls}`}
          inert={i.leaving}
          onAnimationEnd={(e) => {
            if (e.target === e.currentTarget && i.leaving) setItems((xs) => xs.filter((x) => x.id !== i.id));
          }}
        >
          {children(i.k)}
        </div>
      ))}
    </>
  );
}
