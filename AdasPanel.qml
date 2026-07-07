import QtQuick

Item {
    id: root

    property real cruiseSpeed: 120
    property bool laneKeepActive: true
    property real speedLimit: 130
    property real followDistance: 2.5
    property string driveMode: "COMFORT"
    property color borderAccent: "#262d3d"           // NEW

    implicitWidth: 600
    implicitHeight: 60

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: "#10141f"
        border.color: root.borderAccent
        border.width: 1.5
        Behavior on border.color { ColorAnimation { duration: 400 } }
    }

    Row {
        anchors.centerIn: parent
        spacing: 60

        Column {
            spacing: 4
            Text { anchors.horizontalCenter: parent.horizontalCenter
                   text: "CRUISE"; color: "#5a6378"
                   font.family: "Bahnschrift"; font.pixelSize: 9; font.letterSpacing: 1.2 }
            Text { anchors.horizontalCenter: parent.horizontalCenter
                   text: Math.round(root.cruiseSpeed); color: "#ffffff"
                   font.family: "Bahnschrift"; font.pixelSize: 16; font.weight: Font.Medium }
        }
        Column {
            spacing: 4
            Text { anchors.horizontalCenter: parent.horizontalCenter
                   text: "LANE"; color: "#5a6378"
                   font.family: "Bahnschrift"; font.pixelSize: 9; font.letterSpacing: 1.2 }
            Text { anchors.horizontalCenter: parent.horizontalCenter
                   text: root.laneKeepActive ? "● ACTIVE" : "○ OFF"
                   color: root.laneKeepActive ? "#00c896" : "#5a6378"
                   font.family: "Bahnschrift"; font.pixelSize: 13; font.weight: Font.Medium }
        }
        Column {
            spacing: 4
            Text { anchors.horizontalCenter: parent.horizontalCenter
                   text: "LIMIT"; color: "#5a6378"
                   font.family: "Bahnschrift"; font.pixelSize: 9; font.letterSpacing: 1.2 }
            Text { anchors.horizontalCenter: parent.horizontalCenter
                   text: Math.round(root.speedLimit); color: "#ffffff"
                   font.family: "Bahnschrift"; font.pixelSize: 16; font.weight: Font.Medium }
        }
        Column {
            spacing: 4
            Text { anchors.horizontalCenter: parent.horizontalCenter
                   text: "DISTANCE"; color: "#5a6378"
                   font.family: "Bahnschrift"; font.pixelSize: 9; font.letterSpacing: 1.2 }
            Text { anchors.horizontalCenter: parent.horizontalCenter
                   text: root.followDistance.toFixed(1) + "s"; color: "#ffffff"
                   font.family: "Bahnschrift"; font.pixelSize: 16; font.weight: Font.Medium }
        }
        Column {
            spacing: 4
            Text { anchors.horizontalCenter: parent.horizontalCenter
                   text: "DRIVE MODE"; color: "#5a6378"
                   font.family: "Bahnschrift"; font.pixelSize: 9; font.letterSpacing: 1.2 }
            Text { anchors.horizontalCenter: parent.horizontalCenter
                   text: root.driveMode
                   color: root.driveMode === "SPORT" ? "#ff2d2d"
                        : root.driveMode === "SPORT+" ? "#ff0066"
                        : root.driveMode === "ECO" ? "#00e68a"
                        : root.driveMode === "INDIVIDUAL" ? "#e8a87c"
                        : "#00d4ff"
                   font.family: "Bahnschrift"; font.pixelSize: 14
                   font.weight: Font.Medium; font.letterSpacing: 1.5 }
        }
    }
}