//@ pragma UseQApplication

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

ShellRoot {
    // Keep one snapshot across loaders and monitors. Opening System always
    // starts a refresh, including switches from Clock or Media.
    Process {
        id: statsProcess
        command: ["python3", "-S", Quickshell.shellDir + "/system-info.py"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { ControlState.stats = JSON.parse(text) }
                catch (error) { console.warn("system-info:", error) }
            }
        }
    }
    Timer {
        interval: 3000
        repeat: true
        triggeredOnStart: true
        running: ControlState.menu === "dashboard"
        onTriggered: if (!statsProcess.running) statsProcess.running = true
    }
    IpcHandler {
        target: "control"
        function toggleReserve(): void {
            ControlState.reserveSpace = !ControlState.reserveSpace;
        }
    }
    // Keep the default devices tracked for the strip and OSD.
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    }
    Variants {
        model: Quickshell.screens
        delegate: Scope {
            required property var modelData
            ScreenPanel {
                id: strip
                screen: modelData
                retracting: menuPanel.visible && !menuPanel.fromBottom
                displayedMenu: menuPanel.displayedMenu
            }
            BottomTabs {
                id: tabs
                screen: modelData
            }
            MenuPanel {
                id: menuPanel
                tabsHovered: tabs.hovered
                tabHeight: tabs.implicitHeight
                barHovered: strip.barHovered
                screen: modelData
                buttonCenter: menuPanel.fromBottom
                    ? menuPanel.width / 2 + tabs.centerOffset(menuPanel.displayedMenu)
                    : strip.buttonCenter
                barBottom: strip.barBottom
                assignedScreenName: modelData.name
            }
            SpaceReservation {
                screen: modelData
            }
        }
    }
    NotificationHub {
        id: notifications
    }
    Variants {
        model: Quickshell.screens
        delegate: Alerts {
            required property var modelData
            screen: modelData
            hub: notifications
        }
    }
}
