import QtQuick
import QtQuick.Shapes

// Controls placed by hand on the 1280x800 canvas, as in the LVGL app. Each control shows `value` and reports a
// change through a signal, so the caller decides what it writes to the store.
QtObject {
    // y is the baseline, as in LVGL's text(). LVGL draws Inter with tabular figures and no other OpenType feature,
    // so no kerning or contextual forms either.
    component Label: Text {
        property real baselineY
        y: baselineY - baselineOffset
        font.features: ({ tnum: 1, kern: 0, calt: 0 })
    }

    // LVGL's ease_out.
    component EaseOut: NumberAnimation {
        easing.type: Easing.BezierSpline
        easing.bezierCurve: [0, 0, 0.58, 1, 1, 1]
    }

    // Frosted glass: a translucent white fill with a white rim. Children sit inside the rim, as LVGL lays them out.
    component Glass: Rectangle {
        id: glass
        property real fill
        property real rim
        // LVGL's shadow(): its width, y offset and opacity. A width of 0 draws none.
        property int shadow
        property int shadowY
        property real shadowOpacity
        default property alias content: inner.data
        color: Qt.alpha("white", fill)
        border.color: Qt.alpha("white", rim)
        radius: height / 2

        Image {
            z: -1
            x: -(Math.floor(glass.shadow / 2) + 1)
            y: glass.shadowY + x
            visible: glass.shadow > 0
            source: visible ? `image://shadow/${glass.width},${glass.height},${glass.radius},${glass.shadow},${glass.shadowY}` : ""
            opacity: glass.shadowOpacity
        }
        Item {
            id: inner
            anchors.fill: parent
            anchors.margins: 1
        }
    }

    component GlassCard: Glass {
        fill: 0.45
        rim: 0.7
        radius: 30
        shadow: 24
        shadowY: 6
        shadowOpacity: 0.06
    }

    component FieldLabel: Label {
        color: "#8E8E93"
        font.pixelSize: 22
    }

    component BigValue: Label {
        color: "#1C1C1E"
        font.family: "Inter Display"
        font.pixelSize: 56
    }

    // A 300x70 pill at the left column's x, with a label and a right-aligned value.
    component RowPill: GlassCard {
        id: pill
        required property string label
        required property string value
        x: 40
        width: 300
        height: 70
        radius: 35

        FieldLabel {
            x: 24
            baselineY: 43
            text: pill.label
        }
        Label {
            x: 270 - width
            baselineY: 47
            text: pill.value
            color: "#1C1C1E"
            font.family: "Inter Display"
            font.pixelSize: 32
        }
    }

    // Ten dots, filled in proportion to pct.
    component DotMeter: Row {
        id: meter
        property int pct
        spacing: 5

        Repeater {
            model: 10

            Rectangle {
                required property int index
                width: 9
                height: 9
                radius: 4.5
                color: index < Math.floor((meter.pct + 5) / 10) ? "#2C2C2E" : "#D1D1D6"
            }
        }
    }

    // An On | Off switch. The tapped half picks.
    component Segmented: Glass {
        id: segmented
        property bool value
        signal picked(bool on)
        width: 172
        height: 46
        fill: 0.35
        rim: 0.7
        // LVGL clips the knob, which sits inside the rim, to the track.
        clip: true

        Rectangle {
            x: segmented.value ? 0 : 86
            width: 86
            height: 46
            radius: 23
            color: "#111111"

            Behavior on x {
                EaseOut {
                    duration: 150
                }
            }
        }
        Repeater {
            model: ["On", "Off"]

            Label {
                required property string modelData
                required property int index
                readonly property bool selected: (index === 0) === segmented.value
                x: 43 + index * 86 - width / 2
                baselineY: 32
                text: modelData
                color: selected ? "white" : "#A1A1A6"
                font.pixelSize: 24
                font.weight: selected ? Font.DemiBold : Font.Normal
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: mouse => {
                const on = mouse.x < width / 2;
                if (on !== segmented.value)
                    segmented.picked(on);
            }
        }
    }

    // Follows the finger on a 160-wide track, with 16 px extra touch area. marker is the knob's width.
    component TrackArea: MouseArea {
        property int marker
        signal moved(real value)
        anchors.fill: parent
        anchors.margins: -16
        onPressed: mouse => follow(mouse.x)
        onPositionChanged: mouse => follow(mouse.x)

        function follow(x: real) {
            moved(Math.min(Math.max((x - 16 - marker / 2) / (160 - marker), 0), 1));
        }
    }

    // A 160x8 bar that a drag fills, greyed while its light is off.
    component BrightnessBar: Rectangle {
        id: bar
        property real value
        property bool lit
        signal moved(real value)
        width: 160
        height: 8
        radius: 4
        color: "#E5E5EA"

        Rectangle {
            width: Math.round(bar.value * 160)
            height: 8
            radius: 4
            color: bar.lit ? "#1C1C1E" : "#E5E5EA"
        }
        TrackArea {
            onMoved: value => bar.moved(value)
        }
    }

    // A 160x6 track with a knob that a drag moves.
    component ColorSlider: Item {
        id: slider
        property real value
        signal moved(real value)
        width: 160
        height: 6

        Rectangle {
            anchors.fill: parent
            radius: 3
            color: "#E5E5EA"
            // LVGL clips the 10 px knob to the 6 px track.
            clip: true

            Rectangle {
                x: Math.floor(slider.value * 150)
                y: -2
                width: 10
                height: 10
                radius: 5
                color: "#1C1C1E"
            }
        }
        TrackArea {
            marker: 10
            onMoved: value => slider.moved(value)
        }
    }

    // A dark pill button with white text.
    component InkButton: Rectangle {
        id: button
        property alias text: label.text
        width: 210
        height: 60
        radius: 30
        color: Qt.alpha("#111111", tap.pressed ? 0.75 : 1)

        Label {
            id: label
            x: (button.width - width) / 2
            baselineY: 39
            color: "white"
            font.pixelSize: 24
            font.weight: Font.DemiBold
        }
        MouseArea {
            id: tap
            anchors.fill: parent
        }
    }

    // A Lucide icon whose 24-unit grid fills size x size.
    component Icon: Shape {
        id: icon
        required property string name
        property int size: 24
        property color color
        width: size
        height: size
        antialiasing: true

        ShapePath {
            scale: Qt.size(icon.size / 24, icon.size / 24)
            strokeColor: icon.color
            // Lucide strokes are 2 of the 24 units, as in the icon font LVGL draws.
            strokeWidth: icon.size / 12
            fillColor: icon.name === "moon" ? icon.color : "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: ({
                        "wind": "M12.8 19.6A2 2 0 1 0 14 16H2M17.5 8a2.5 2.5 0 1 1 2 4H2M9.8 4.4A2 2 0 1 1 11 8H2",
                        "lightbulb": "M15 14c.2-1 .7-1.7 1.5-2.5 1-.9 1.5-2.2 1.5-3.5A6 6 0 0 0 6 8c0 1 .2 2.2 1.5 3.5.7.7 1.3 1.5 1.5 2.5M9 18h6M10 22h4",
                        "droplet": "M12 22a7 7 0 0 0 7-7c0-2-1-3.9-3-5.5s-3.5-4-4-6.5c-.5 2.5-2 4.9-4 6.5C6 11.1 5 13 5 15a7 7 0 0 0 7 7z",
                        "zap": "M4 14a1 1 0 0 1-.78-1.63l9.9-10.2a.5.5 0 0 1 .86.46l-1.92 6.02A1 1 0 0 0 13 10h7a1 1 0 0 1 .78 1.63l-9.9 10.2a.5.5 0 0 1-.86-.46l1.92-6.02A1 1 0 0 0 11 14z",
                        "leveling": "M3 12h18M6 12v8M4 20h4M18 12v8M16 20h4M12 12V7.5M14 5.5a2 2 0 1 1-4 0a2 2 0 1 1 4 0",
                        "chevron-left": "m15 18-6-6 6-6",
                        "wifi": "M12 20h.01M2 8.82a15 15 0 0 1 20 0M5 12.859a10 10 0 0 1 14 0M8.5 16.429a5 5 0 0 1 7 0",
                        "moon": "M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z"
                    })[icon.name]
            }
        }
    }
}
