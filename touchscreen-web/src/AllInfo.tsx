import { InkButton } from './controls';
import { Icon } from './icons';
import { dispatch, useApp } from './store';

type Rows = [string, string][];

function InfoCard({ x, top, height, title, rows }: { x: number; top: number; height: number; title: string; rows: Rows }) {
  return (
    <section className="info-card glass-card" style={{ left: x, top, height }}>
      <h2 className="info-title">{title}</h2>
      {rows.map(([label, value]) => (
        <div key={label} className="info-row">
          <span className="info-label">{label}</span>
          <span className="info-value num">{value}</span>
        </div>
      ))}
    </section>
  );
}

const f1 = (v: number) => v.toFixed(1);
const f2 = (v: number) => v.toFixed(2);

const COL = [32, 442.67, 853.33];

export function AllInfo() {
  const t = useApp((s) => s.telemetry);
  const back = useApp((s) => s.nav.returnTo);
  const { summary: s, battery: b, solarCharger: sc, gridCharger: g, inverter: inv } = t;
  return (
    <>
      <button className="allinfo-back" onClick={() => dispatch({ type: 'navigate', page: back })}>
        <Icon name="chevron-left" size={28} />
        <span>All Info</span>
      </button>
      <InfoCard x={COL[0]} top={90} height={340} title="Summary" rows={[
        ['Current In', `${f1(s.currentInA)} A`],
        ['Current Out', `${f1(s.currentOutA)} A`],
        ['Net Current', `${f1(s.netCurrentA)} A`],
        ['Power In', `${s.powerInW} W`],
        ['Power Out', `${s.powerOutW} W`],
        ['Net Power', `${s.netPowerW} W`],
      ]} />
      <InfoCard x={COL[0]} top={445} height={330} title="Battery" rows={[
        ['State of Charge', `${b.socPct}%`],
        ['Voltage', `${f1(b.voltageV)} V`],
        ['Current', `${f1(b.currentA)} A`],
        ['Min Cell Voltage', `${f2(b.minCellV)} V`],
        ['Max Cell Voltage', `${f2(b.maxCellV)} V`],
      ]} />
      <InfoCard x={COL[1]} top={90} height={340} title="Solar Charger" rows={[
        ['Output', sc.output],
        ['Input Voltage', `${f1(sc.inputV)} V`],
        ['Input Power', `${sc.inputW} W`],
        ['Charge Current', `${f1(sc.chargeA)} A`],
        ['State', sc.state],
        ['Yield Today', `${f1(sc.yieldTodayKWh)} kWh`],
      ]} />
      <InfoCard x={COL[1]} top={445} height={195} title="Grid Charger" rows={[
        ['Output Voltage', `${f1(g.outputV)} V`],
        ['Charge Current', `${f1(g.chargeA)} A`],
      ]} />
      <InfoCard x={COL[2]} top={90} height={215} title="Inverter" rows={[
        ['Input Voltage', `${f1(inv.inputV)} V`],
        ['Output Voltage', `${inv.outputV} V`],
        ['Load', `${inv.loadW} W`],
      ]} />
      <section className="info-card glass-card compute" style={{ left: COL[2], top: 320, height: 410 }}>
        <h2 className="info-title">Compute</h2>
        <p className="compute-text">Latch the computer's power so the body controller can't switch it off</p>
        <InkButton>Latch Power</InkButton>
        <InkButton>Reboot Device</InkButton>
      </section>
    </>
  );
}
