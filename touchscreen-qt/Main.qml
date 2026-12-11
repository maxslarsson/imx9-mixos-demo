pragma ComponentBehavior: Bound
import QtQuick

// The shell: house and hotspots, status bar, music pill, and moving between pages.
Window {
    id: window

    // Circle centres as fractions of the house render, from house/hotspots.json.
    required property var hotspotCentres
    // "home", or the page whose column is open.
    property string page: "home"
    // All Info covers whatever page is open.
    property bool allInfoOpen: false
    readonly property bool home: page === "home"
    readonly property var hotspots: [
        {
            page: "air",
            label: "Air",
            icon: "wind"
        },
        {
            page: "lights",
            label: "Lights",
            icon: "lightbulb"
        },
        {
            page: "water",
            label: "Water",
            icon: "droplet"
        },
        {
            page: "power",
            label: "Power",
            icon: "zap"
        },
        {
            page: "leveling",
            label: "Leveling",
            icon: "leveling"
        }
    ]
    property int clockMinutes: 12 * 60 + 22

    width: 1280
    height: 800
    color: "#F2F2F4"
    visible: true
    visibility: Qt.platform.pluginName === "linuxfb" ? Window.FullScreen : Window.AutomaticVisibility

    // A frosted button that turns dark while its page is open.
    component HotspotButton: Widgets.Glass {
        id: button
        property bool checked
        property color ink: checked ? "white" : "#2C2C2E"
        signal clicked
        rim: 0.6
        shadow: 14
        shadowY: 4
        shadowOpacity: 0.08
        color: Qt.alpha(checked ? "#141416" : "white", tap.pressed ? 0.5 : checked ? 0.88 : fill)

        Behavior on color {
            ColorAnimation {
                duration: 150
            }
        }
        Behavior on ink {
            ColorAnimation {
                duration: 150
            }
        }

        MouseArea {
            id: tap
            anchors.fill: parent
            onClicked: button.clicked()
        }
    }

    // Fades in when its page opens. Leaving Home, it waits for the house to start moving and slides in from the left.
    component DetailColumn: Item {
        id: column
        required property string page
        width: 420
        height: 800
        opacity: 0
        visible: opacity > 0
        state: window.page === column.page ? "open" : window.home ? "home" : ""
        states: [
            State {
                name: "home"
            },
            State {
                name: "open"
                PropertyChanges {
                    column.opacity: 1
                }
            }
        ]
        transitions: [
            Transition {
                from: "home"
                to: "open"
                SequentialAnimation {
                    PauseAnimation {
                        duration: 60
                    }
                    ParallelAnimation {
                        Widgets.EaseOut {
                            property: "opacity"
                            duration: 220
                        }
                        Widgets.EaseOut {
                            target: column
                            property: "x"
                            from: -24
                            to: 0
                            duration: 220
                        }
                    }
                }
            },
            Transition {
                to: "open"
                Widgets.EaseOut {
                    property: "opacity"
                    duration: 220
                }
            },
            Transition {
                from: "open"
                NumberAnimation {
                    property: "opacity"
                    duration: 150
                }
            }
        ]
    }

    Item {
        id: house
        x: window.home ? 268 : 453
        y: 32
        width: 750
        height: 740

        Behavior on x {
            NumberAnimation {
                duration: 260
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.4, 0, 0.2, 1, 1, 1]
            }
        }

        // All four renders stay loaded so switching a light swaps them instantly.
        Repeater {
            model: ["main-off_bath-off", "main-off_bath-on", "main-on_bath-off", "main-on_bath-on"]

            Image {
                required property string modelData
                source: `house/${modelData}.png`
                visible: modelData === `main-${Store.mainLight.on ? "on" : "off"}_bath-${Store.bathroomLight.on ? "on" : "off"}`
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: window.page = "home"
        }
        Repeater {
            model: window.hotspots

            Item {
                id: hotspot
                required property var modelData
                readonly property int cx: Math.floor(window.hotspotCentres[modelData.page][0] * house.width)
                readonly property int cy: Math.floor(window.hotspotCentres[modelData.page][1] * house.height)

                function toggle() {
                    window.page = window.page === modelData.page ? "home" : modelData.page;
                }

                HotspotButton {
                    id: circle
                    x: hotspot.cx - 48
                    y: hotspot.cy - 48
                    width: 96
                    height: 96
                    fill: 0.28
                    checked: window.page === hotspot.modelData.page
                    onClicked: hotspot.toggle()

                    Widgets.Icon {
                        anchors.centerIn: parent
                        size: 32
                        name: hotspot.modelData.icon
                        color: circle.ink
                    }
                }
                // Tinted more so the label reads over the dark render.
                HotspotButton {
                    x: hotspot.cx - Math.floor(width / 2)
                    y: hotspot.cy + 60
                    width: Math.ceil(label.implicitWidth) + 34
                    height: 44
                    fill: 0.45
                    onClicked: hotspot.toggle()

                    Widgets.Label {
                        id: label
                        x: 16
                        baselineY: 31
                        text: hotspot.modelData.label
                        color: "#3A3A3C"
                        font.pixelSize: 24
                    }
                }
            }
        }
    }

    // Bottom left on Home: a now-playing pill with a static progress bar.
    Widgets.Glass {
        id: music
        readonly property int knobX: 308 + Math.floor(0.05 * (120 - 12))
        x: 40
        y: 699
        width: 440
        height: 56
        fill: 0.35
        rim: 0.6
        opacity: window.home ? 1 : 0

        // Fades in 110 ms late. The delay reads targetValue because window.home may be stale when the fade starts.
        Behavior on opacity {
            id: musicFade
            SequentialAnimation {
                PauseAnimation {
                    duration: musicFade.targetValue ? 110 : 0
                }
                NumberAnimation {
                    duration: 150
                }
            }
        }

        Widgets.Label {
            x: 27
            baselineY: 37
            text: "Music ›"
            color: "#8E8E93"
            font.pixelSize: 24
        }
        Widgets.Label {
            x: 143
            width: 150
            baselineY: 40
            text: "Got It Bad"
            elide: Text.ElideRight
            color: "#3A3A3C"
            font.family: "Inter Display"
            font.pixelSize: 32
        }
        Rectangle {
            x: 308
            y: 25
            width: 120
            height: 6
            radius: 3
            color: "#E5E5EA"
        }
        Rectangle {
            x: 308
            y: 25
            width: music.knobX - 308 + 6
            height: 6
            radius: 3
            color: "#1C1C1E"
        }
        Rectangle {
            x: music.knobX
            y: 22
            width: 12
            height: 12
            radius: 6
            color: "#1C1C1E"
        }
    }

    Widgets.Label {
        x: 32
        baselineY: 60
        text: window.hotspots.find(h => h.page === window.page)?.label ?? "SN #0002"
        color: "#1C1C1E"
        opacity: 0.85
        font.family: "Inter Display"
        font.pixelSize: 40
    }

    // Top right, right to left: moon, wifi, date and time. Each icon's 24-unit grid ends on the baseline.
    Widgets.Icon {
        x: 1250 - 16
        y: 53 - 16
        size: 16
        name: "moon"
        color: "#8E8E93"
    }
    Widgets.Icon {
        x: 1220 - 18
        y: 53 - 18
        size: 18
        name: "wifi"
        color: "#8E8E93"
    }
    Widgets.Label {
        x: 1188 - width
        baselineY: 54
        text: `September 23  ${String(Math.floor(window.clockMinutes / 60)).padStart(2, "0")}:${String(window.clockMinutes % 60).padStart(2, "0")}`
        color: "#8E8E93"
        font.pixelSize: 24
    }
    Timer {
        interval: 60 * 1000
        running: true
        repeat: true
        onTriggered: window.clockMinutes = (window.clockMinutes + 1) % (24 * 60)
    }

    // Bottom right, shown only on detail pages.
    Widgets.Label {
        x: 1248 - width
        baselineY: 759
        text: "All Info ›"
        color: "#8E8E93"
        font.pixelSize: 22
        opacity: window.home ? 0 : 1

        Behavior on opacity {
            id: linkFade
            SequentialAnimation {
                PauseAnimation {
                    duration: linkFade.targetValue ? 60 : 0
                }
                NumberAnimation {
                    duration: 200
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            anchors.margins: -16
            enabled: !window.home
            onClicked: window.allInfoOpen = true
        }
    }

    DetailColumn {
        page: "air"
        Screens.Air {}
    }
    DetailColumn {
        page: "power"
        Screens.Power {}
    }
    DetailColumn {
        page: "lights"
        Screens.Lights {}
    }
    DetailColumn {
        page: "water"
        Screens.Water {}
    }
    DetailColumn {
        page: "leveling"
        Screens.Leveling {}
    }

    Screens.AllInfo {
        opacity: window.allInfoOpen ? 1 : 0
        visible: opacity > 0
        onBack: window.allInfoOpen = false

        Behavior on opacity {
            NumberAnimation {
                duration: 250
            }
        }
    }
}
