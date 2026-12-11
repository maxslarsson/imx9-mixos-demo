pragma Singleton
import QtQuick

// The mock values the on-screen controls change.
QtObject {
    component Light: QtObject {
        property bool on: true
        property real brightness: 1
        property real color
    }

    property bool hvacOn: false
    property bool stoveOutletsOn: false
    property bool solarChargingOn: true
    readonly property Light mainLight: Light {
        color: 0.7
    }
    readonly property Light bathroomLight: Light {
        color: 0.5
    }
    property bool pumpOn: true
    property bool heaterOn: false
}
