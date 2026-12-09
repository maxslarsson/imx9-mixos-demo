import { useEffect, useState } from 'react';
import { AllInfo } from './AllInfo';
import { House } from './House';
import { Icon } from './icons';
import { panels, titles } from './panels';
import { Presence } from './Presence';
import { dispatch, isDetail, useApp, type DetailPage, type Page } from './store';

function StatusBar() {
  const clock = useApp((s) => s.clock);
  return (
    <div className="status num">
      <span className="status-text">{`${clock.date}  ${clock.time}`}</span>
      {clock.wifi && <Icon name="wifi" size={18} />}
      {clock.nightMode && <Icon name="moon" size={16} />}
    </div>
  );
}

function MusicPill() {
  const music = useApp((s) => s.music);
  return (
    <div className="music glass-faint">
      <span className="music-label">
        Music <Icon name="chevron-right" size={20} />
      </span>
      <span className="music-title">{music.title}</span>
      <span className="music-bar">
        <span className="music-knob" style={{ left: `${music.progress * 100}%` }} />
      </span>
    </div>
  );
}

// SPEC §7: home <-> detail slides the column, detail <-> detail crossfades it.
const panelClasses = (from: DetailPage | null, to: DetailPage | null) => ({
  enter: from === null ? 'anim-panel-in' : 'anim-fade-in-150',
  leave: to === null ? 'anim-panel-out' : 'anim-fade-out-100',
});
const fade150 = () => ({ enter: 'anim-fade-in-150', leave: 'anim-fade-out-150' });

function Main({ page }: { page: Page }) {
  const serial = useApp((s) => s.unit.serial);
  const detail = isDetail(page) ? page : null;
  return (
    <>
      <Presence k={detail ? titles[detail] : serial} classes={fade150} className="title">
        {(t) => t}
      </Presence>
      <StatusBar />
      <House page={page} />
      <div className="leftcol-wrap">
        <Presence k={detail} classes={panelClasses} className="leftcol">
          {(p) => {
            const Panel = panels[p];
            return <Panel />;
          }}
        </Presence>
      </div>
      <div className={`fader${detail ? ' faded' : ''}`}>
        <MusicPill />
      </div>
      <div className={`fader${detail ? '' : ' faded'}`}>
        <button className="allinfo-link" onClick={() => dispatch({ type: 'navigate', page: 'allinfo' })}>
          All Info <Icon name="chevron-right" size={22} />
        </button>
      </div>
    </>
  );
}

function useStageScale() {
  const fit = () => Math.min(window.innerWidth / 1280, window.innerHeight / 800);
  const [scale, setScale] = useState(fit);
  useEffect(() => {
    const onResize = () => setScale(fit());
    window.addEventListener('resize', onResize);
    return () => window.removeEventListener('resize', onResize);
  }, []);
  return scale;
}

export function App() {
  const page = useApp((s) => s.nav.page);
  const returnTo = useApp((s) => s.nav.returnTo);
  const scale = useStageScale();
  const info = page === 'allinfo';
  return (
    <div className="viewport" onContextMenu={(e) => e.preventDefault()}>
      <div className="stage" style={{ transform: `scale(${scale})` }}>
        {/* The outgoing layer goes inert at once, so it takes no taps while it fades. */}
        <div className={`layer${info ? ' layer-hidden' : ''}`} inert={info}>
          <Main page={info ? returnTo : page} />
        </div>
        <div className={`layer${info ? '' : ' layer-hidden'}`} inert={!info}>
          <AllInfo />
        </div>
      </div>
    </div>
  );
}
