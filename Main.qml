import QtQuick
import QtQuick.Controls
import QtWebSockets

Window {
    id: root
    width: 1280
    height: 850
    visible: true
    title: "Mercedes-EQ Digital Cockpit"

    // ── Engine signals (from Engine_ECU) ──
    property real engineRpm: 800
    property real vehicleSpeedKmh: 0
    property real throttlePct: 0
    property real engineLoadPct: 0
    property real coolantTemp: 92
    property real fuelLevel: 68
    property real rangeKm: 0
    property int  gearPosition: 3      // 0=P, 1=R, 2=N, 3=D, 4=S
    readonly property string gear: ["P","R","N","D","S"][gearPosition] || "P"

    // ── BCM signals ──
    property bool turnLeft: false
    property bool turnRight: false
    property bool hazard: false
    property bool lowBeam: false
    property bool highBeam: false
    property bool fogLights: false
    property bool brakePressed: false
    property bool reverseGear: false
    property bool doorFL: false
    property bool doorFR: false
    property bool doorRL: false
    property bool doorRR: false
    property bool trunkOpen: false
    property bool hoodOpen: false
    property bool parkingBrake: true
    property bool seatbeltDriver: false
    property real ambientTemp: 22

    readonly property bool anyDoorOpen: doorFL || doorFR || doorRL || doorRR || trunkOpen || hoodOpen

    // ── ADAS signals ──
    property bool cruiseActive: false
    property bool cruiseStandby: false
    property int  cruiseSetSpeed: 0
    property int  distanceLevel: 0
    property bool laneKeepActive: false
    property bool laneDepartureLeft: false
    property bool laneDepartureRight: false
    property bool handsOnWheel: true
    property int  distanceToLead: 255
    property real relativeSpeed: 0
    property int  collisionWarning: 0   // 0=none, 1=info, 2=warn, 3=brake
    property bool leadVehiclePresent: false

    // ── UI state ──
    property bool useMph: false
    property bool showStimulator: true
    property string currentTheme: "Mercedes-EQ"
    property string driveMode: "COMFORT"

    // ── Live data source: CAN BRIDGE via WebSocket ──
    property bool canConnected: false

    WebSocket {
        id: canSocket
        url: "ws://localhost:5555"
        active: true

        onTextMessageReceived: function(message) {
            try {
                var d = JSON.parse(message)

                // Engine
                if (d.EngineRPM        !== undefined) root.engineRpm       = d.EngineRPM
                if (d.VehicleSpeed     !== undefined) root.vehicleSpeedKmh = d.VehicleSpeed
                if (d.ThrottlePosition !== undefined) root.throttlePct     = d.ThrottlePosition
                if (d.EngineLoad       !== undefined) root.engineLoadPct   = d.EngineLoad
                if (d.CoolantTemp      !== undefined) root.coolantTemp     = d.CoolantTemp
                if (d.FuelLevel        !== undefined) root.fuelLevel       = d.FuelLevel
                if (d.Range            !== undefined) root.rangeKm         = d.Range
                if (d.GearPosition     !== undefined) root.gearPosition    = d.GearPosition

                // BCM
                if (d.TurnLeft         !== undefined) root.turnLeft        = d.TurnLeft  === 1
                if (d.TurnRight        !== undefined) root.turnRight       = d.TurnRight === 1
                if (d.Hazard           !== undefined) root.hazard          = d.Hazard    === 1
                if (d.LowBeam          !== undefined) root.lowBeam         = d.LowBeam   === 1
                if (d.HighBeam         !== undefined) root.highBeam        = d.HighBeam  === 1
                if (d.FogLights        !== undefined) root.fogLights       = d.FogLights === 1
                if (d.Brake            !== undefined) root.brakePressed    = d.Brake     === 1
                if (d.Reverse          !== undefined) root.reverseGear     = d.Reverse   === 1
                if (d.DoorFL           !== undefined) root.doorFL          = d.DoorFL    === 1
                if (d.DoorFR           !== undefined) root.doorFR          = d.DoorFR    === 1
                if (d.DoorRL           !== undefined) root.doorRL          = d.DoorRL    === 1
                if (d.DoorRR           !== undefined) root.doorRR          = d.DoorRR    === 1
                if (d.Trunk            !== undefined) root.trunkOpen       = d.Trunk     === 1
                if (d.Hood             !== undefined) root.hoodOpen        = d.Hood      === 1
                if (d.ParkingBrake     !== undefined) root.parkingBrake    = d.ParkingBrake    === 1
                if (d.SeatbeltDriver   !== undefined) root.seatbeltDriver  = d.SeatbeltDriver  === 1
                if (d.AmbientTemp      !== undefined) root.ambientTemp     = d.AmbientTemp

                // ADAS
                if (d.CruiseActive       !== undefined) root.cruiseActive       = d.CruiseActive  === 1
                if (d.CruiseStandby      !== undefined) root.cruiseStandby      = d.CruiseStandby === 1
                if (d.CruiseSetSpeed     !== undefined) root.cruiseSetSpeed     = d.CruiseSetSpeed
                if (d.DistanceLevel      !== undefined) root.distanceLevel      = d.DistanceLevel
                if (d.LaneKeepActive     !== undefined) root.laneKeepActive     = d.LaneKeepActive     === 1
                if (d.LaneDepartureLeft  !== undefined) root.laneDepartureLeft  = d.LaneDepartureLeft  === 1
                if (d.LaneDepartureRight !== undefined) root.laneDepartureRight = d.LaneDepartureRight === 1
                if (d.HandsOnWheel       !== undefined) root.handsOnWheel       = d.HandsOnWheel       === 1
                if (d.DistanceToLead     !== undefined) root.distanceToLead     = d.DistanceToLead
                if (d.RelativeSpeed      !== undefined) root.relativeSpeed      = d.RelativeSpeed
                if (d.CollisionWarning   !== undefined) root.collisionWarning   = d.CollisionWarning
                if (d.LeadVehiclePresent !== undefined) root.leadVehiclePresent = d.LeadVehiclePresent === 1

                // Drive mode
                if (d.DriveMode !== undefined) root.driveMode = d.DriveMode
            } catch (e) {
                console.log("JSON parse error:", e)
            }
        }

        onStatusChanged: function(status) {
            if (status === WebSocket.Open) {
                console.log("[CAN] connected to bridge")
                root.canConnected = true
            } else if (status === WebSocket.Closed) {
                console.log("[CAN] disconnected from bridge")
                root.canConnected = false
                reconnectTimer.start()
            } else if (status === WebSocket.Error) {
                console.log("[CAN] error:", canSocket.errorString)
                root.canConnected = false
                reconnectTimer.start()
            }
        }
    }

    Timer {
        id: reconnectTimer
        interval: 2000
        repeat: false
        onTriggered: {
            canSocket.active = false
            canSocket.active = true
        }
    }

    // ── Live ticking clock ──
    property string currentTime: Qt.formatDateTime(new Date(), "hh:mm")
    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: root.currentTime = Qt.formatDateTime(new Date(), "hh:mm")
    }

    // ── Theme system ──
    readonly property var themes: {
        "Mercedes-EQ": { bg1: "#050810", bg2: "#080c18", bg3: "#030508", trim: "#8c9baf" },
        "Carbon":   { bg1: "#070a10", bg2: "#0a0d14", bg3: "#050709", trim: "#3a4254" },
        "Midnight": { bg1: "#000814", bg2: "#001a2e", bg3: "#000408", trim: "#1e5fa3" },
        "Royal":    { bg1: "#0a0118", bg2: "#1a0533", bg3: "#050010", trim: "#7a4cd3" },
        "Crimson":  { bg1: "#0f0000", bg2: "#1a0505", bg3: "#080000", trim: "#a33232" },
        "Ember":    { bg1: "#0f0700", bg2: "#1a0f00", bg3: "#080300", trim: "#c08020" },
        "Forest":   { bg1: "#000f08", bg2: "#001a14", bg3: "#000805", trim: "#2e8a5f" }
    }
    readonly property var theme: themes[currentTheme] || themes["Carbon"]

    readonly property color modeAccent:
        driveMode === "SPORT" ? "#ff2d2d"
        : driveMode === "SPORT+" ? "#ff0066"
        : driveMode === "ECO" ? "#00e68a"
        : driveMode === "INDIVIDUAL" ? "#e8a87c"
        : "#00d4ff"  // COMFORT default

    readonly property bool fuelWarning: fuelLevel < 15
    readonly property bool coolantWarning: coolantTemp > 110
    readonly property bool overspeed: vehicleSpeedKmh > 200

    readonly property real displaySpeed: useMph ? vehicleSpeedKmh * 0.621371 : vehicleSpeedKmh
    readonly property real maxDisplaySpeed: useMph ? 160 : 240
    readonly property real majorStepSpeed: useMph ? 20 : 20
    readonly property real minorStepSpeed: useMph ? 5 : 10
    readonly property string speedUnits: useMph ? "mph" : "km/h"
    readonly property real redZoneSpeed: useMph ? 130 : 200

    Shortcut { sequence: "Ctrl+H"; context: Qt.ApplicationShortcut
               onActivated: root.showStimulator = !root.showStimulator }
    Shortcut { sequence: "Ctrl+U"; context: Qt.ApplicationShortcut
               onActivated: root.useMph = !root.useMph }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.theme.bg1
                           Behavior on color { ColorAnimation { duration: 400 } } }
            GradientStop { position: 0.5; color: root.theme.bg2
                           Behavior on color { ColorAnimation { duration: 400 } } }
            GradientStop { position: 1.0; color: root.theme.bg3
                           Behavior on color { ColorAnimation { duration: 400 } } }
        }
    }

    // ── CAN connection indicator ──
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 14
        z: 100
        width: 92
        height: 22
        radius: 4
        color: "#10141f"
        border.color: root.canConnected ? "#00c896" : "#ff5252"
        border.width: 1
        Behavior on border.color { ColorAnimation { duration: 300 } }

        Row {
            anchors.centerIn: parent
            spacing: 6

            Rectangle {
                width: 6; height: 6
                radius: 3
                color: root.canConnected ? "#00c896" : "#ff5252"
                anchors.verticalCenter: parent.verticalCenter
                Behavior on color { ColorAnimation { duration: 300 } }
                SequentialAnimation on opacity {
                    running: root.canConnected
                    loops: Animation.Infinite
                    NumberAnimation { from: 1.0; to: 0.4; duration: 800 }
                    NumberAnimation { from: 0.4; to: 1.0; duration: 800 }
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.canConnected ? "CAN LIVE" : "NO CAN"
                color: "#8a92a8"
                font.family: "Bahnschrift"
                font.pixelSize: 10
                font.letterSpacing: 1.0
            }
        }
    }

    // ── Top-right toolbar ──
    Row {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 10
        z: 100
        spacing: 6

        ComboBox {
            id: themePicker
            width: 120; height: 28
            model: ["Mercedes-EQ", "Carbon", "Midnight", "Royal", "Crimson", "Ember", "Forest"]
            currentIndex: 0
            onCurrentTextChanged: root.currentTheme = currentText
            opacity: hovered ? 1.0 : 0.6
            Behavior on opacity { NumberAnimation { duration: 200 } }
            background: Rectangle {
                color: themePicker.hovered ? "#1a1f2e" : "#10141f"
                border.color: root.theme.trim
                border.width: 1; radius: 4
                Behavior on border.color { ColorAnimation { duration: 400 } }
            }
            contentItem: Text {
                leftPadding: 10
                text: themePicker.displayText
                color: "#8a92a8"
                font.family: "Bahnschrift"; font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
        }

        Button {
            width: 60; height: 28
            opacity: hovered ? 1.0 : 0.5
            onClicked: root.useMph = !root.useMph
            background: Rectangle {
                color: parent.hovered ? "#1a1f2e" : "#10141f"
                border.color: root.useMph ? root.modeAccent : "#3a4254"
                border.width: 1; radius: 4
                Behavior on border.color { ColorAnimation { duration: 200 } }
            }
            contentItem: Text {
                text: root.useMph ? "mph" : "km/h"
                color: root.useMph ? root.modeAccent : "#8a92a8"
                font.family: "Bahnschrift"; font.pixelSize: 11
                font.weight: Font.Medium; font.letterSpacing: 1.0
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            Behavior on opacity { NumberAnimation { duration: 200 } }
        }

        Button {
            width: 32; height: 28
            opacity: hovered ? 1.0 : 0.5
            onClicked: root.showStimulator = !root.showStimulator
            background: Rectangle {
                color: parent.hovered ? "#1a1f2e" : "#10141f"
                border.color: "#3a4254"
                border.width: 1; radius: 4
            }
            contentItem: Text {
                text: root.showStimulator ? "−" : "≡"
                color: "#8a92a8"
                font.pixelSize: 16; font.weight: Font.Bold
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            Behavior on opacity { NumberAnimation { duration: 200 } }
        }
    }

    // ── Main cluster column ──
    Column {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 14

        StatusBar {
            width: parent.width
            currentTime: root.currentTime
            outdoorTemp: Math.round(root.ambientTemp)
            rangeKm: Math.round(root.rangeKm)
            driveMode: root.driveMode
            leftSignal: root.turnLeft
            rightSignal: root.turnRight
            borderAccent: root.theme.trim
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 30

            Speedometer {
                value: root.engineRpm
                maxValue: 8000
                majorStep: 1000
                minorStep: 250
                labelDivisor: 1000
                units: "RPM x1000"
                redZoneStart: 6500
                accentColor: root.modeAccent
                borderAccent: root.theme.trim
            }

            CenterPanel {
                anchors.verticalCenter: parent.verticalCenter
                gear: root.gear
                fuelLevel: root.fuelLevel
                coolantTemp: root.coolantTemp
                odometer: 42815
                tripDistance: 328.4
                accentColor: root.modeAccent
                borderAccent: root.theme.trim
                modeAccent: root.modeAccent
            }

            Speedometer {
                value: root.displaySpeed
                maxValue: root.maxDisplaySpeed
                majorStep: root.majorStepSpeed
                minorStep: root.minorStepSpeed
                labelDivisor: 1
                units: root.speedUnits
                redZoneStart: root.redZoneSpeed
                accentColor: root.modeAccent
                borderAccent: root.theme.trim
            }
        }

        AdasPanel {
            width: parent.width
            cruiseSpeed: root.useMph ? Math.round(root.cruiseSetSpeed * 0.621371) : root.cruiseSetSpeed
            laneKeepActive: root.laneKeepActive
            speedLimit: root.useMph ? 80 : 130
            followDistance: root.distanceLevel * 0.8 + 0.5
            driveMode: root.driveMode
            borderAccent: root.theme.trim
        }

        TelltalePanel {
            width: parent.width
            warningGeneral: root.overspeed
            absActive: false
            espActive: false
            oilLow: false
            batteryLow: false
            engineCheck: root.coolantWarning
            seatbeltOff: !root.seatbeltDriver
            doorOpen: root.anyDoorOpen
            lowBeam: root.lowBeam
            highBeam: root.highBeam
            fogLights: root.fogLights
            borderAccent: root.theme.trim
        }

        // ── Mercedes Ambient Lighting Strip ──
        Item {
            width: parent.width
            height: 12

            // Outer glow layer
            Rectangle {
                anchors.centerIn: parent
                width: parent.width * 0.85
                height: 10
                radius: 5
                color: "transparent"
                border.color: root.modeAccent
                border.width: 2
                opacity: ambientPulse.ambientOp * 0.3
                Behavior on border.color { ColorAnimation { duration: 400 } }
            }
            // Core glow
            Rectangle {
                anchors.centerIn: parent
                width: parent.width * 0.8
                height: 6
                radius: 3
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 0.2; color: root.modeAccent }
                    GradientStop { position: 0.5; color: root.modeAccent }
                    GradientStop { position: 0.8; color: root.modeAccent }
                    GradientStop { position: 1.0; color: "transparent" }
                }
                opacity: ambientPulse.ambientOp * (0.4 + root.throttlePct / 100 * 0.4)
                Behavior on opacity { NumberAnimation { duration: 150 } }
            }
            // Inner bright line
            Rectangle {
                anchors.centerIn: parent
                width: parent.width * 0.7
                height: 2
                radius: 1
                color: root.modeAccent
                opacity: ambientPulse.ambientOp * 0.8
                Behavior on color { ColorAnimation { duration: 400 } }
            }
        }

        Item {
            id: ambientPulse
            property real ambientOp: 0.5
            SequentialAnimation on ambientOp {
                running: true
                loops: Animation.Infinite
                NumberAnimation {
                    from: 0.3; to: 0.85
                    duration: root.driveMode === "SPORT+" ? 600 : root.driveMode === "SPORT" ? 900 : 1800
                    easing.type: Easing.InOutSine
                }
                NumberAnimation {
                    from: 0.85; to: 0.3
                    duration: root.driveMode === "SPORT+" ? 600 : root.driveMode === "SPORT" ? 900 : 1800
                    easing.type: Easing.InOutSine
                }
            }
        }
    }

    // ── Mercedes Three-Pointed Star Watermark ──
    Canvas {
        id: mercedesStar
        anchors.centerIn: parent
        width: 120
        height: 120
        z: 1
        opacity: starPulse.starOp

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var cx = width / 2
            var cy = height / 2
            var r = width / 2 - 10

            // Draw three-pointed star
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
            ctx.lineWidth = 1.5
            ctx.stroke()

            // Circle around star
            ctx.beginPath()
            ctx.arc(cx, cy, r + 4, 0, Math.PI * 2)
            ctx.strokeStyle = root.modeAccent
            ctx.lineWidth = 1
            ctx.stroke()
        }

        onVisibleChanged: requestPaint()
        Component.onCompleted: requestPaint()
        Connections {
            target: root
            function onModeAccentChanged() { mercedesStar.requestPaint() }
        }
    }

    Item {
        id: starPulse
        property real starOp: 0.12
        SequentialAnimation on starOp {
            running: true
            loops: Animation.Infinite
            NumberAnimation { from: 0.08; to: 0.18; duration: 2500; easing.type: Easing.InOutSine }
            NumberAnimation { from: 0.18; to: 0.08; duration: 2500; easing.type: Easing.InOutSine }
        }
    }

    // ── COLLISION WARNING BANNER (overlay) ──
    Rectangle {
        id: cwBanner
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 40
        z: 200
        visible: root.collisionWarning > 0
        width: 480
        height: 70
        radius: 8
        color: root.collisionWarning >= 2 ? "#aa1a1a" : "#aa6618"
        border.color: "#ffffff"
        border.width: 2

        SequentialAnimation on opacity {
            running: root.collisionWarning > 0
            loops: Animation.Infinite
            NumberAnimation { from: 1.0; to: 0.4; duration: root.collisionWarning >= 2 ? 200 : 500 }
            NumberAnimation { from: 0.4; to: 1.0; duration: root.collisionWarning >= 2 ? 200 : 500 }
        }

        Column {
            anchors.centerIn: parent
            spacing: 4
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.collisionWarning >= 2 ? "⚠ BRAKE !" : "▼ COLLISION WARNING"
                color: "white"
                font.family: "Bahnschrift"
                font.pixelSize: 22
                font.weight: Font.Bold
                font.letterSpacing: 2
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Lead vehicle " + root.distanceToLead + " m   "
                      + (root.relativeSpeed < 0 ? "closing " : "opening ")
                      + Math.abs(root.relativeSpeed).toFixed(1) + " km/h"
                color: "white"
                font.family: "Bahnschrift"
                font.pixelSize: 13
                opacity: 0.9
            }
        }
    }

    // ── HANDS OFF WHEEL warning ──
    Rectangle {
        id: hooWarning
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: root.collisionWarning > 0 ? 120 : 40
        z: 199
        visible: root.laneKeepActive && !root.handsOnWheel
        width: 320
        height: 40
        radius: 6
        color: "#996600"
        border.color: "#ffcc66"
        border.width: 1

        SequentialAnimation on opacity {
            running: hooWarning.visible
            loops: Animation.Infinite
            NumberAnimation { from: 1.0; to: 0.5; duration: 400 }
            NumberAnimation { from: 0.5; to: 1.0; duration: 400 }
        }

        Text {
            anchors.centerIn: parent
            text: "✋  HANDS ON WHEEL"
            color: "white"
            font.family: "Bahnschrift"
            font.pixelSize: 14
            font.weight: Font.Bold
            font.letterSpacing: 1.5
        }
    }

    // ── Manual stimulator (sliders disabled while CAN is live) ──
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 20
        height: 80
        radius: 8
        color: "#0d1117"
        border.color: root.theme.trim
        border.width: 1
        Behavior on border.color { ColorAnimation { duration: 400 } }

        visible: root.showStimulator
        opacity: root.showStimulator ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 200 } }

        Row {
            anchors.centerIn: parent
            spacing: 16

            Column { spacing: 2
                Text { text: "RPM (manual)"; color: "#8a92a8"; font.pixelSize: 9 }
                Slider { width: 130; from: 0; to: 8000
                         enabled: !root.canConnected
                         onValueChanged: if (!root.canConnected) root.engineRpm = value }
            }
            Column { spacing: 2
                Text { text: "Speed (manual)"; color: "#8a92a8"; font.pixelSize: 9 }
                Slider { width: 130; from: 0; to: 240
                         enabled: !root.canConnected
                         onValueChanged: if (!root.canConnected) root.vehicleSpeedKmh = value }
            }
            Column { spacing: 2
                Text { text: "Fuel"; color: "#8a92a8"; font.pixelSize: 9 }
                Slider { width: 100; from: 0; to: 100; value: 68
                         enabled: !root.canConnected
                         onValueChanged: if (!root.canConnected) root.fuelLevel = value }
            }
            Column { spacing: 2
                Text { text: "Coolant"; color: "#8a92a8"; font.pixelSize: 9 }
                Slider { width: 100; from: 60; to: 130; value: 92
                         enabled: !root.canConnected
                         onValueChanged: if (!root.canConnected) root.coolantTemp = value }
            }
            Column { spacing: 2
                Text { text: "Mode"; color: "#8a92a8"; font.pixelSize: 9 }
                ComboBox { width: 110
                           model: ["COMFORT","SPORT","SPORT+","ECO","INDIVIDUAL"]
                           currentIndex: 0
                           onCurrentTextChanged: root.driveMode = currentText }
            }
        }
    }
}