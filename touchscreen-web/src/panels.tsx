import { BrightnessBar, Big, Card, ColorSlider, DotMeter, InkButton, Label, RowPill, Segmented } from './controls';
import { autoLevel } from './live';
import { useApp, type AppState, type DetailPage } from './store';

// Card tops and heights are stage y coordinates from SPEC §5 and §6.
function Air() {
  const air = useApp((s) => s.air);
  return (
    <>
      <Card top={85} height={385}>
        <Label>HVAC</Label>
        <Segmented toggle="air.hvacOn" />
        <Label>Temperature</Label>
        <Big>{air.temperatureF}°F</Big>
        <Label>Humidity</Label>
        <Big>{air.humidityPct}%</Big>
      </Card>
      <RowPill top={488} label="VOC" value={air.voc} />
      <RowPill top={575} label="CO2" value={air.co2} />
    </>
  );
}

function Power() {
  const power = useApp((s) => s.power);
  return (
    <>
      <Card top={85} height={290}>
        <Label>Battery</Label>
        <Big>{power.batteryPct}%</Big>
        <DotMeter pct={power.batteryPct} />
        <Label>Source</Label>
        <Big>{power.source}</Big>
      </Card>
      <Card top={390} height={170} align="middle">
        <Label>Stove &amp; Outlets</Label>
        <Segmented toggle="power.stoveOutletsOn" />
      </Card>
      <Card top={575} height={175} align="middle">
        <Label>Solar Charging</Label>
        <Segmented toggle="power.solarChargingOn" />
      </Card>
    </>
  );
}

function LightCard({ top, room, title }: { top: number; room: keyof AppState['lights']; title: string }) {
  return (
    <Card top={top} height={290} center>
      <Label>{title}</Label>
      <Segmented toggle={room === 'main' ? 'lights.main.on' : 'lights.bathroom.on'} />
      <Label>Brightness</Label>
      <BrightnessBar room={room} />
      <Label>Color</Label>
      <ColorSlider room={room} />
    </Card>
  );
}

function Lights() {
  return (
    <>
      <LightCard top={85} room="main" title="Main" />
      <LightCard top={390} room="bathroom" title="Bathroom" />
    </>
  );
}

function Water() {
  const water = useApp((s) => s.water);
  return (
    <>
      <Card top={85} height={290}>
        <Label>Fresh Tank</Label>
        <Big>{water.freshPct}%</Big>
        <DotMeter pct={water.freshPct} />
        <Label>Grey Tank</Label>
        <Big>{water.greyPct}%</Big>
      </Card>
      <Card top={390} height={250} align="middle">
        <Label>Pump</Label>
        <Segmented toggle="water.pumpOn" />
        <Label>Water Heater</Label>
        <Segmented toggle="water.heaterOn" />
      </Card>
      <RowPill top={657} label="Flow" value={`${water.flowGpm.toFixed(1)} gpm`} />
    </>
  );
}

const deg = (v: number) => `${v.toFixed(1)}°`;

function Leveling() {
  const lv = useApp((s) => s.leveling);
  return (
    <>
      <Card top={85} height={290}>
        <Label>Pitch</Label>
        <Big>{deg(lv.pitchDeg)}</Big>
        <Label>Roll</Label>
        <Big>{deg(lv.rollDeg)}</Big>
      </Card>
      <RowPill top={392} label="Status" value={lv.status} />
      <InkButton onClick={autoLevel} style={{ position: 'absolute', top: 480, left: 0, width: 300, height: 64 }}>
        Auto Level
      </InkButton>
    </>
  );
}

export const panels: Record<DetailPage, () => React.JSX.Element> = { air: Air, power: Power, lights: Lights, water: Water, leveling: Leveling };

export const titles: Record<DetailPage, string> = { air: 'Air', power: 'Power', lights: 'Lights', water: 'Water', leveling: 'Leveling' };
