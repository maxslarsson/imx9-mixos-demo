import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { App } from './App';
import { startFpsProbe } from './fps';
import { startLive } from './live';
import { dispatch, type Page } from './store';
import './styles.css';

const query = new URLSearchParams(location.search);
if (query.has('kiosk')) document.documentElement.classList.add('kiosk');
if (query.has('fps')) startFpsProbe();

// Deep links for screenshots and previews, e.g. #power or #lights&main=off.
const [start, ...flags] = location.hash.slice(1).split('&');
if (['air', 'lights', 'water', 'power', 'leveling', 'allinfo'].includes(start)) dispatch({ type: 'navigate', page: start as Page });
if (flags.includes('main=off')) dispatch({ type: 'toggle', toggle: 'lights.main.on', value: false });
if (flags.includes('bath=off')) dispatch({ type: 'toggle', toggle: 'lights.bathroom.on', value: false });

startLive();
createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <App />
  </StrictMode>,
);
