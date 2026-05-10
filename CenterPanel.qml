import QtQuick

Item {
    id: root

    property string gear: "D"
    property real fuelLevel: 68
    property real coolantTemp: 92
    property real odometer: 42815
    property real tripDistance: 328.4
    property color accentColor: "#00c896"
    property color borderAccent: "#262d3d"

    implicitWidth: 300
    implicitHeight: 400

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: "#0d1117"
        border.color: root.borderAccent
        border.width: 1.5
        Behavior on border.color { ColorAnimation { duration: 400 } }
    }

    Column {
        anchors.fill: parent
        anchors.margins: 26
        spacing: 20

        Item {
            width: parent.width
            height: 88

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                text: root.gear
                color: "#ffffff"
                font.family: "Bahnschrift"
                font.pixelSize: 72
                font.weight: Font.Light
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                text: "GEAR"
                color: "#5a6378"
                font.family: "Bahnschrift"
                font.pixelSize: 9
                font.letterSpacing: 1.5
                font.weight: Font.Medium
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 20
            Repeater {
                model: ["P", "R", "N", "D", "S"]
                Text {
                    text: modelData
                    color: modelData === root.gear ? "#ffffff" : "#3a4254"
                    font.family: "Bahnschrift"
                    font.pixelSize: 14
                    font.weight: modelData === root.gear ? Font.Medium : Font.Normal
                }
            }
        }

        Item { width: parent.width; height: 4 }

        LinearGauge {
            width: parent.width
            label: "FUEL"
            value: root.fuelLevel
            maxValue: 100
            units: "%"
            warningLow: 15
            accentColor: root.accentColor
        }

        LinearGauge {
            width: parent.width
            label: "COOLANT"
            value: root.coolantTemp
            maxValue: 130
            units: "°C"
            warningHigh: 110
            accentColor: root.accentColor
        }

        Rectangle {
            width: parent.width
            height: 1
            color: root.borderAccent
            Behavior on color { ColorAnimation { duration: 400 } }
        }

        Column {
            width: parent.width
            spacing: 12

            Row {
                width: parent.width
                Text {
                    text: "ODOMETER"
                    color: "#5a6378"
                    font.family: "Bahnschrift"
                    font.pixelSize: 9
                    font.letterSpacing: 1.5
                }
                Item { width: parent.width - x - odoVal.width; height: 1 }
                Text {
                    id: odoVal
                    text: root.odometer.toLocaleString(Qt.locale("en_US"), 'f', 0) + " km"
                    color: "#e8eaed"
                    font.family: "Bahnschrift"
                    font.pixelSize: 15
                    font.weight: Font.Light
                }
            }

            Row {
                width: parent.width
                Text {
                    text: "TRIP"
                    color: "#5a6378"
                    font.family: "Bahnschrift"
                    font.pixelSize: 9
                    font.letterSpacing: 1.5
                }
                Item { width: parent.width - x - tripVal.width; height: 1 }
                Text {
                    id: tripVal
                    text: root.tripDistance.toFixed(1) + " km"
                    color: "#e8eaed"
                    font.family: "Bahnschrift"
                    font.pixelSize: 14
                    font.weight: Font.Light
                }
            }
        }
    }
}