import { useSyncExternalStore } from 'react';

export type DetailPage = 'air' | 'lights' | 'water' | 'power' | 'leveling';
export type Page = 'home' | DetailPage | 'allinfo';

export interface Light {
  on: boolean;
  brightness: number;
  color: number;
}

export interface Telemetry {
  summary: { currentInA: number; currentOutA: number; netCurrentA: number; powerInW: number; powerOutW: number; netPowerW: number };
  battery: { socPct: number; voltageV: number; currentA: number; minCellV: number; maxCellV: number };
  solarCharger: { output: string; inputV: number; inputW: number; chargeA: number; state: string; yieldTodayKWh: number };
  gridCharger: { outputV: number; chargeA: number };
  inverter: { inputV: number; outputV: number; loadW: number };
}

export interface AppState {
  unit: { serial: string };
  clock: { date: string; time: string; wifi: boolean; nightMode: boolean };
  music: { title: string; progress: number };
  air: { hvacOn: boolean; temperatureF: number; humidityPct: number; voc: number; co2: number };
  power: { batteryPct: number; source: string; stoveOutletsOn: boolean; solarChargingOn: boolean };
  lights: { main: Light; bathroom: Light };
  telemetry: Telemetry;
  water: { freshPct: number; greyPct: number; pumpOn: boolean; heaterOn: boolean; flowGpm: number };
  leveling: { pitchDeg: number; rollDeg: number; status: 'Level' | 'Leveling…' };
  // The detail page All Info returns to.
  nav: { page: Page; returnTo: DetailPage };
}

export const initialState: AppState = {
  unit: { serial: 'SN #0002' },
  clock: { date: 'September 23', time: '12:22', wifi: true, nightMode: true },
  music: { title: 'Got It Bad', progress: 0.05 },
  air: { hvacOn: false, temperatureF: 65, humidityPct: 46, voc: 0, co2: 431 },
  power: { batteryPct: 66, source: 'Solar', stoveOutletsOn: false, solarChargingOn: true },
  lights: {
    main: { on: true, brightness: 1.0, color: 0.7 },
    bathroom: { on: true, brightness: 1.0, color: 0.5 },
  },
  telemetry: {
    summary: { currentInA: 7.7, currentOutA: 23.9, netCurrentA: -16.2, powerInW: 204, powerOutW: 635, netPowerW: -430 },
    battery: { socPct: 66, voltageV: 26.6, currentA: -16.2, minCellV: 3.32, maxCellV: 3.32 },
    solarCharger: { output: 'Connected', inputV: 135.5, inputW: 207, chargeA: 7.7, state: 'Bulk', yieldTodayKWh: 1.2 },
    gridCharger: { outputV: 26.6, chargeA: 0.0 },
    inverter: { inputV: 26.5, outputV: 110, loadW: 0 },
  },
  water: { freshPct: 78, greyPct: 22, pumpOn: true, heaterOn: false, flowGpm: 0.0 },
  leveling: { pitchDeg: 0.2, rollDeg: -0.4, status: 'Level' },
  nav: { page: 'home', returnTo: 'air' },
};

export type Toggle =
  | 'air.hvacOn'
  | 'power.stoveOutletsOn'
  | 'power.solarChargingOn'
  | 'lights.main.on'
  | 'lights.bathroom.on'
  | 'water.pumpOn'
  | 'water.heaterOn';

const toggles: Record<Toggle, { get: (s: AppState) => boolean; set: (s: AppState, v: boolean) => AppState }> = {
  'air.hvacOn': { get: (s) => s.air.hvacOn, set: (s, v) => ({ ...s, air: { ...s.air, hvacOn: v } }) },
  'power.stoveOutletsOn': { get: (s) => s.power.stoveOutletsOn, set: (s, v) => ({ ...s, power: { ...s.power, stoveOutletsOn: v } }) },
  'power.solarChargingOn': { get: (s) => s.power.solarChargingOn, set: (s, v) => ({ ...s, power: { ...s.power, solarChargingOn: v } }) },
  'lights.main.on': { get: (s) => s.lights.main.on, set: (s, v) => ({ ...s, lights: { ...s.lights, main: { ...s.lights.main, on: v } } }) },
  'lights.bathroom.on': { get: (s) => s.lights.bathroom.on, set: (s, v) => ({ ...s, lights: { ...s.lights, bathroom: { ...s.lights.bathroom, on: v } } }) },
  'water.pumpOn': { get: (s) => s.water.pumpOn, set: (s, v) => ({ ...s, water: { ...s.water, pumpOn: v } }) },
  'water.heaterOn': { get: (s) => s.water.heaterOn, set: (s, v) => ({ ...s, water: { ...s.water, heaterOn: v } }) },
};

export const getToggle = (s: AppState, t: Toggle) => toggles[t].get(s);

export type Action =
  | { type: 'navigate'; page: Page }
  | { type: 'toggle'; toggle: Toggle; value: boolean }
  | { type: 'light'; room: keyof AppState['lights']; field: 'brightness' | 'color'; value: number }
  | { type: 'clock'; date: string; time: string }
  | { type: 'telemetry'; telemetry: Telemetry }
  | { type: 'leveling'; leveling: AppState['leveling'] };

const isDetail = (p: Page): p is DetailPage => p !== 'home' && p !== 'allinfo';

export function reduce(s: AppState, a: Action): AppState {
  switch (a.type) {
    case 'navigate':
      return { ...s, nav: { page: a.page, returnTo: isDetail(s.nav.page) ? s.nav.page : s.nav.returnTo } };
    case 'toggle':
      return toggles[a.toggle].set(s, a.value);
    case 'light':
      return { ...s, lights: { ...s.lights, [a.room]: { ...s.lights[a.room], [a.field]: a.value } } };
    case 'clock':
      return { ...s, clock: { ...s.clock, date: a.date, time: a.time } };
    case 'telemetry':
      return { ...s, telemetry: a.telemetry };
    case 'leveling':
      return { ...s, leveling: a.leveling };
  }
}

let state = initialState;
const listeners = new Set<() => void>();

export function dispatch(a: Action) {
  state = reduce(state, a);
  listeners.forEach((l) => l());
}

const subscribe = (l: () => void) => {
  listeners.add(l);
  return () => listeners.delete(l);
};

// Selectors must return a slice or a primitive, never a fresh object.
export function useApp<T>(select: (s: AppState) => T): T {
  return useSyncExternalStore(subscribe, () => select(state));
}

export { isDetail };
