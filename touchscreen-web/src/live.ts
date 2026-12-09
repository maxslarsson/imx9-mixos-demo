import { dispatch, initialState, type Telemetry } from './store';

const MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

// The mock clock starts at September 23 12:22 and runs at wall-clock speed.
const BASE = new Date(new Date().getFullYear(), 8, 23, 12, 22, 0).getTime();
const START = Date.now();

function clockAt(now: number) {
  const d = new Date(BASE + (now - START));
  const time = `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`;
  return { date: `${MONTHS[d.getMonth()]} ${d.getDate()}`, time };
}

const round = (v: number, places: number) => Math.round(v * 10 ** places) / 10 ** places;

export function jitter(base: Telemetry, rand: () => number): Telemetry {
  const wobble = (v: number, span: number, places: number) => round(v + (rand() - 0.5) * 2 * span, places);
  const currentInA = wobble(base.summary.currentInA, 0.2, 1);
  const currentOutA = wobble(base.summary.currentOutA, 0.3, 1);
  const powerInW = Math.round(wobble(base.summary.powerInW, 5, 0));
  const powerOutW = Math.round(wobble(base.summary.powerOutW, 6, 0));
  const netCurrentA = round(currentInA - currentOutA, 1);
  return {
    summary: { currentInA, currentOutA, netCurrentA, powerInW, powerOutW, netPowerW: powerInW - powerOutW },
    battery: { ...base.battery, currentA: netCurrentA, voltageV: wobble(base.battery.voltageV, 0.05, 1) },
    solarCharger: { ...base.solarCharger, inputW: powerInW + 3, chargeA: currentInA, inputV: wobble(base.solarCharger.inputV, 0.4, 1) },
    gridCharger: base.gridCharger,
    inverter: { ...base.inverter, inputV: wobble(base.inverter.inputV, 0.05, 1) },
  };
}

export function startLive() {
  const tick = () => {
    dispatch({ type: 'clock', ...clockAt(Date.now()) });
    dispatch({ type: 'telemetry', telemetry: jitter(initialState.telemetry, Math.random) });
  };
  window.setInterval(tick, 1000);
}

export function autoLevel() {
  dispatch({ type: 'leveling', leveling: { ...initialState.leveling, status: 'Leveling…' } });
  window.setTimeout(() => dispatch({ type: 'leveling', leveling: { pitchDeg: 0, rollDeg: 0, status: 'Level' } }), 1800);
}
