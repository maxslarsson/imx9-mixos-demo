import QtQuick

// Each page's cards, and All Info. Values are mock data. Only switches and sliders change state.
QtObject {
    // A card in the left column.
    component Card: Widgets.GlassCard {
        x: 40
        width: 300
    }

    // Two labelled values, with a dot meter under the first unless meter is negative.
    component ValuesCard: Card {
        id: card
        required property string label1
        required property string value1
        property int meter: -1
        required property string label2
        required property string value2
        y: 85
        height: 290

        Widgets.FieldLabel {
            x: 28
            baselineY: 52
            text: card.label1
        }
        Widgets.BigValue {
            x: 28
            baselineY: 112
            text: card.value1
        }
        Widgets.DotMeter {
            x: 28
            y: 129
            pct: card.meter
            visible: card.meter >= 0
        }
        Widgets.FieldLabel {
            x: 28
            baselineY: 187
            text: card.label2
        }
        Widgets.BigValue {
            x: 28
            baselineY: 248
            text: card.value2
        }
    }

    // A label over an On | Off switch.
    component ToggleCard: Card {
        id: card
        required property string label
        property bool value
        signal picked(bool on)

        Widgets.FieldLabel {
            x: 28
            baselineY: 54
            text: card.label
        }
        Widgets.Segmented {
            x: 28
            y: 80
            value: card.value
            onPicked: on => card.picked(on)
        }
    }

    component Air: Item {
        Card {
            y: 85
            height: 385

            Widgets.FieldLabel {
                x: 28
                baselineY: 54
                text: "HVAC"
            }
            Widgets.Segmented {
                x: 28
                y: 80
                value: Store.hvacOn
                onPicked: on => Store.hvacOn = on
            }
            Widgets.FieldLabel {
                x: 28
                baselineY: 166
                text: "Temperature"
            }
            Widgets.BigValue {
                x: 28
                baselineY: 227
                text: "65°F"
            }
            Widgets.FieldLabel {
                x: 28
                baselineY: 280
                text: "Humidity"
            }
            Widgets.BigValue {
                x: 28
                baselineY: 345
                text: "46%"
            }
        }
        Widgets.RowPill {
            y: 488
            label: "VOC"
            value: "0"
        }
        Widgets.RowPill {
            y: 575
            label: "CO2"
            value: "431"
        }
    }

    component Power: Item {
        ValuesCard {
            label1: "Battery"
            value1: "66%"
            meter: 66
            label2: "Source"
            value2: "Solar"
        }
        ToggleCard {
            y: 390
            height: 170
            label: "Stove & Outlets"
            value: Store.stoveOutletsOn
            onPicked: on => Store.stoveOutletsOn = on
        }
        ToggleCard {
            y: 575
            height: 175
            label: "Solar Charging"
            value: Store.solarChargingOn
            onPicked: on => Store.solarChargingOn = on
        }
    }

    component LightCard: Card {
        id: card
        required property string name
        required property Store.Light light

        Widgets.FieldLabel {
            x: 150 - width / 2
            baselineY: 52
            text: card.name
        }
        Widgets.Segmented {
            x: 64
            y: 72
            value: card.light.on
            onPicked: on => card.light.on = on
        }
        Widgets.FieldLabel {
            x: 150 - width / 2
            baselineY: 165
            text: "Brightness"
        }
        Widgets.BrightnessBar {
            x: 70
            y: 183
            value: card.light.brightness
            lit: card.light.on
            onMoved: value => card.light.brightness = value
        }
        Widgets.FieldLabel {
            x: 150 - width / 2
            baselineY: 228
            text: "Color"
        }
        Widgets.ColorSlider {
            x: 70
            y: 247
            value: card.light.color
            onMoved: value => card.light.color = value
        }
    }

    component Lights: Item {
        LightCard {
            y: 85
            height: 285
            name: "Main"
            light: Store.mainLight
        }
        LightCard {
            y: 385
            height: 305
            name: "Bathroom"
            light: Store.bathroomLight
        }
    }

    component Water: Item {
        ValuesCard {
            label1: "Fresh Tank"
            value1: "78%"
            meter: 78
            label2: "Grey Tank"
            value2: "22%"
        }
        Card {
            y: 391
            height: 250

            Widgets.FieldLabel {
                x: 28
                baselineY: 54
                text: "Pump"
            }
            Widgets.Segmented {
                x: 28
                y: 80
                value: Store.pumpOn
                onPicked: on => Store.pumpOn = on
            }
            Widgets.FieldLabel {
                x: 28
                baselineY: 160
                text: "Water Heater"
            }
            Widgets.Segmented {
                x: 28
                y: 186
                value: Store.heaterOn
                onPicked: on => Store.heaterOn = on
            }
        }
        Widgets.RowPill {
            y: 657
            label: "Flow"
            value: "0.0 gpm"
        }
    }

    component Leveling: Item {
        ValuesCard {
            label1: "Pitch"
            value1: "0.2°"
            label2: "Roll"
            value2: "-0.4°"
        }
        Widgets.RowPill {
            y: 391
            label: "Status"
            value: "Level"
        }
        Widgets.InkButton {
            x: 85
            y: 481
            text: "Auto Level"
        }
    }

    // Telemetry cards, a Compute card and a back button over everything else.
    component AllInfo: Rectangle {
        id: allInfo
        signal back
        width: 1280
        height: 800
        color: "#F2F2F4"

        // Swallows taps meant for what is underneath.
        MouseArea {
            anchors.fill: parent
        }

        // Each card is a title over label / value rows `pitch` px apart.
        Repeater {
            model: [
                {
                    title: "Summary",
                    x: 40,
                    y: 90,
                    h: 340,
                    pitch: 40,
                    rows: [["Current In", "7.7 A"], ["Current Out", "23.9 A"], ["Net Current", "-16.2 A"], ["Power In", "204 W"], ["Power Out", "635 W"], ["Net Power", "-430 W"]]
                },
                {
                    title: "Battery",
                    x: 40,
                    y: 445,
                    h: 330,
                    pitch: 44,
                    rows: [["State of Charge", "66%"], ["Voltage", "26.6 V"], ["Current", "-16.2 A"], ["Min Cell Voltage", "3.32 V"], ["Max Cell Voltage", "3.32 V"]]
                },
                {
                    title: "Solar Charger",
                    x: 447,
                    y: 90,
                    h: 340,
                    pitch: 40,
                    rows: [["Output", "Connected"], ["Input Voltage", "135.5 V"], ["Input Power", "207 W"], ["Charge Current", "7.7 A"], ["State", "Bulk"], ["Yield Today", "1.2 kWh"]]
                },
                {
                    title: "Grid Charger",
                    x: 447,
                    y: 445,
                    h: 195,
                    pitch: 44,
                    rows: [["Output Voltage", "26.6 V"], ["Charge Current", "0.0 A"]]
                },
                {
                    title: "Inverter",
                    x: 854,
                    y: 90,
                    h: 215,
                    pitch: 40,
                    rows: [["Input Voltage", "26.5 V"], ["Output Voltage", "110 V"], ["Load", "0 W"]]
                }
            ]

            Widgets.GlassCard {
                id: card
                required property var modelData
                x: modelData.x
                y: modelData.y
                width: 386
                height: modelData.h

                Widgets.Label {
                    x: 193 - width / 2
                    baselineY: 50
                    text: card.modelData.title
                    color: "#8E8E93"
                    font.pixelSize: 24
                }
                Repeater {
                    model: card.modelData.rows

                    Item {
                        id: row
                        required property var modelData
                        required property int index
                        readonly property int baselineY: 98 + index * card.modelData.pitch

                        Widgets.FieldLabel {
                            x: 30
                            baselineY: row.baselineY
                            text: row.modelData[0]
                        }
                        Widgets.Label {
                            x: 346 - width
                            baselineY: row.baselineY
                            text: row.modelData[1]
                            color: "#1C1C1E"
                            font.pixelSize: 22
                        }
                    }
                }
            }
        }

        Widgets.GlassCard {
            x: 854
            y: 320
            width: 386
            height: 410

            Widgets.Label {
                x: 193 - width / 2
                baselineY: 55
                text: "Compute"
                color: "#8E8E93"
                font.pixelSize: 24
            }
            Widgets.Label {
                x: 30
                width: 326
                baselineY: 98
                text: "Latch the computer's power so the body controller can't switch it off"
                color: "#8E8E93"
                font.pixelSize: 18
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                lineHeight: 31
                lineHeightMode: Text.FixedHeight
            }
            Widgets.InkButton {
                x: 88
                y: 193
                text: "Latch Power"
            }
            Widgets.InkButton {
                x: 88
                y: 302
                text: "Reboot Device"
            }
        }

        // "‹ All Info", tappable as one back button.
        Item {
            x: 16
            y: 20
            width: 240
            height: 64
            opacity: 0.85

            Widgets.Icon {
                x: 2
                y: 7
                size: 56
                name: "chevron-left"
                color: "#1C1C1E"
            }
            Widgets.Label {
                x: 54
                baselineY: 46
                text: "All Info"
                color: "#1C1C1E"
                font.family: "Inter Display"
                font.pixelSize: 40
            }
            MouseArea {
                anchors.fill: parent
                onClicked: allInfo.back()
            }
        }
    }
}
