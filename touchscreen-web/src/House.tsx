import { useState } from 'react';
import frame from './house/hotspots.json';
import bathOffMainOff from './house/main-off_bath-off.png';
import bathOnMainOff from './house/main-off_bath-on.png';
import bathOffMainOn from './house/main-on_bath-off.png';
import bathOnMainOn from './house/main-on_bath-on.png';
import { Icon, type IconName } from './icons';
import { dispatch, isDetail, useApp, type DetailPage, type Page } from './store';

const renders = {
  'on-on': bathOnMainOn,
  'off-on': bathOnMainOff,
  'on-off': bathOffMainOn,
  'off-off': bathOffMainOff,
} as const;
type RenderKey = keyof typeof renders;

// Circle centres are fractions of the 750x740 render, from house/hotspots.json.
const hotspots: { page: DetailPage; label: string; icon: IconName }[] = [
  { page: 'air', label: 'Air', icon: 'wind' },
  { page: 'lights', label: 'Lights', icon: 'lightbulb' },
  { page: 'water', label: 'Water', icon: 'droplet' },
  { page: 'power', label: 'Power', icon: 'zap' },
  { page: 'leveling', label: 'Leveling', icon: 'leveling' },
];

function Render() {
  const main = useApp((s) => s.lights.main.on);
  const bath = useApp((s) => s.lights.bathroom.on);
  const key: RenderKey = `${main ? 'on' : 'off'}-${bath ? 'on' : 'off'}`;
  // Keep the old render underneath while the new one fades in, so nothing flashes.
  const [shown, setShown] = useState({ cur: key, prev: key });
  if (shown.cur !== key) setShown({ cur: key, prev: shown.cur });
  return (
    <>
      {(Object.keys(renders) as RenderKey[]).map((k) => (
        <img key={k} className={`render ${k === shown.cur ? 'render-cur' : k === shown.prev ? 'render-prev' : 'render-hidden'}`} src={renders[k]} alt="" draggable={false} />
      ))}
    </>
  );
}

// Takes Main's page so the house holds still under All Info.
export function House({ page }: { page: Page }) {
  const detail = isDetail(page);
  return (
    <div className={`house${detail ? ' house-detail' : ''}`} onClick={() => detail && dispatch({ type: 'navigate', page: 'home' })}>
      <Render />
      {hotspots.map((h) => {
        const selected = page === h.page;
        const [x, y] = frame[h.page];
        return (
          <button
            key={h.page}
            className={`hotspot${selected ? ' hotspot-selected' : ''}`}
            style={{ left: x * 750, top: y * 740 }}
            onClick={(e) => {
              e.stopPropagation();
              dispatch({ type: 'navigate', page: selected ? 'home' : h.page });
            }}
          >
            <span className="hotspot-circle glass-hotspot">
              <Icon name={h.icon} size={32} />
            </span>
            <span className="hotspot-label glass-hotspot">{h.label}</span>
          </button>
        );
      })}
    </div>
  );
}
