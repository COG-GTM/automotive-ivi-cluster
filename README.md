# 🚗 Automotive IVI Cluster (Qt/QML)

A digital instrument cluster for an automotive IVI system. Renders live CAN
data received over WebSocket from a separate gateway process.

This is the **frontend** of a two-repo project. The backend — simulated ECUs,
DBC, CAN gateway, and record/replay tools — lives in:

**[Cohort15-cmd/automotive-ivi-simulator](https://github.com/Cohort15-cmd/automotive-ivi-simulator)**

---

## What this contains

A QML-based instrument cluster with:

| Component         | Purpose                                              |
|-------------------|------------------------------------------------------|
| `Main.qml`        | Top-level cluster window, WebSocket client, layout   |
| `Speedometer.qml` | Reusable circular gauge (used for RPM and speed)     |
| `CenterPanel.qml` | Gear indicator + fuel + coolant + odometer + trip    |
| `StatusBar.qml`   | Time, ambient temp, range, drive mode, turn signals  |
| `AdasPanel.qml`   | Cruise, lane keep, distance, speed limit             |
| `TelltalePanel.qml` | Warning lights row (ABS, ESP, OIL, BAT, ENG, etc.) |
| `WarningLight.qml` | Reusable telltale light component                   |
| `ArcGauge.qml`    | Generic arc gauge primitive                          |
| `EqsDial.qml`     | Mercedes EQS-style dial concept                      |
| `LinearGauge.qml` | Reusable horizontal bar gauge                        |

Plus a flashing collision-warning banner overlay and a hands-on-wheel warning
that activate based on ADAS messages from the bus.

---

## Live data contract

The cluster connects to `ws://localhost:5555` and expects JSON messages with
keys matching DBC signal names. Example:

```json
{
  "EngineRPM": 3000,
  "VehicleSpeed": 88.5,
  "CruiseActive": 1,
  "CruiseSetSpeed": 120,
  "TurnLeft": 0,
  "CollisionWarning": 1,
  "DistanceToLead": 46
}
```

The full signal set comes from `vehicle.dbc` in the backend repo. Adding a
new signal to the DBC makes it available in the JSON stream automatically —
the cluster just needs to bind a property to it.

## HMI failover

A "CAN LIVE / NO CAN" badge tracks the WebSocket connection state. Manual
sliders at the bottom of the cluster auto-disable while live data is flowing
and re-enable when the bus drops. This pattern matches the failover behavior
expected of real automotive HMIs in test rigs.

---

## Build

### Prerequisites

- Qt 6.5+ with the WebSockets module installed
- CMake 3.16+
- A C++ compiler (MinGW 64-bit on Windows, gcc/clang on Linux)

#### Linux (Ubuntu 24.04, x86-64) setup

Ubuntu 24.04's `apt` repositories ship Qt 6.4.2, which does not satisfy the
`Qt6 6.5` requirement in `CMakeLists.txt`. On x86-64 Ubuntu 24.04, install the
build/runtime system libraries and fetch Qt 6.5.3 (with `qtwebsockets`) using
the Qt Online Installer or `aqtinstall` (on ARM64 Linux, install a native
ARM64 Qt 6.5+ build instead of the `gcc_64` x86-64 kit):

```bash
sudo apt-get update
sudo apt-get install -y \
  cmake g++ make python3 python3-venv \
  libgl-dev libglib2.0-0 libdbus-1-3 libegl1 libxkbcommon0 \
  libxkbcommon-x11-0 libxcb-cursor0 libxcb-icccm4 libxcb-image0 \
  libxcb-keysyms1 libxcb-render-util0 libxcb-shape0 libxcb-xkb1

python3 -m venv ~/aqt-venv
~/aqt-venv/bin/pip install aqtinstall
~/aqt-venv/bin/aqt install-qt linux desktop 6.5.3 gcc_64 -m qtwebsockets -O ~/Qt
```

### Open in Qt Creator

1. File → Open File or Project
2. Select `CMakeLists.txt` in this folder
3. Configure with your Qt 6.5+ kit
4. ▶ Run

### Or build from the command line

```bash
mkdir -p build && cd build
cmake .. -DCMAKE_PREFIX_PATH="$HOME/Qt/6.5.3/gcc_64"
cmake --build .
./appivi_hello   # binary name comes from CMakeLists.txt
```

Adjust `-DCMAKE_PREFIX_PATH` to point to your Qt 6.5+ kit directory (or omit
it if `CMAKE_PREFIX_PATH` is already set in your environment or Qt 6.5+ is
installed in a standard system location). If you change Qt kits in an existing
`build` directory, remove `build/CMakeCache.txt` (or delete `build`) before
re-running `cmake` so CMake does not reuse the cached `Qt6_DIR`. On Linux,
running `./appivi_hello` requires an active display (for headless environments,
install `xvfb` and run `xvfb-run -a env QT_QPA_PLATFORM=xcb ./appivi_hello`).

The cluster will start and immediately try to connect to the gateway. If the
gateway isn't running, the badge will read "NO CAN" and the manual sliders
will be enabled — you can drive the cluster by hand to verify the visuals.

---

## Tech stack

| | |
|---|---|
| Language     | QML, JavaScript, minimal C++ in `main.cpp` |
| Qt version   | 6.5.3 |
| Modules      | QtQuick, QtQuick.Controls, QtWebSockets |
| Build system | CMake |
| Tested on    | Windows 11, MinGW 64-bit |

---

## Author

Youssef El Khaldouni

## License

MIT
