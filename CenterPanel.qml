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

    property color modeAccent: "#00d4ff"

    // Mercedes star watermark (behind content)
    Canvas {
        id: cpStar
        anchors.centerIn: parent
        width: 80
        height: 80
        opacity: 0.06
        z: 0
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var cx = width / 2, cy = height / 2, r = 30
            ctx.beginPath()
            for (var i = 0; i < 3; i++) {
                var angle = (i * 120 - 90) * Math.PI / 180
                var x = cx + Math.cos(angle) * r
                var y = cy + Math.sin(angle) * r
                if (i === 0) ctx.moveTo(x, y)
                else ctx.lineTo(x, y)
            }
            ctx.closePath()
            ctx.strokeStyle = root.modeAccent
            ctx.lineWidth = 1
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(cx, cy, r + 3, 0, Math.PI * 2)
            ctx.strokeStyle = root.modeAccent
            ctx.lineWidth = 0.5
            ctx.stroke()
        }
        Connections {
            target: root
            function onModeAccentChanged() { cpStar.requestPaint() }
        }
        Component.onCompleted: requestPaint()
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