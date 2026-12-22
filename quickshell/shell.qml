//@ pragma UseQApplication

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Pipewire

ShellRoot {
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "fullscreen") Hyprland.refreshWorkspaces()
        }
    }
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
            readonly property var output: Hyprland.monitors.values.find(m => m.name === modelData.name)
            // Hyprland uses workspace fullscreen state for both maximize and fullscreen.
            readonly property bool hideTabs: !!output?.activeWorkspace?.hasFullscreen
            onHideTabsChanged: {
                if (hideTabs && ControlState.bottomMenu && ControlState.monitor === modelData.name)
                    ControlState.close()
            }
            ScreenPanel {
                id: strip
                screen: modelData
                retracting: menuPanel.visible && !menuPanel.fromBottom
                displayedMenu: menuPanel.displayedMenu
            }
            BottomTabs {
                id: tabs
                visible: !hideTabs
                screen: modelData
            }
            MenuPanel {
                id: menuPanel
                tabsHovered: tabs.hovered
                tabHeight: hideTabs ? 0 : tabs.implicitHeight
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
                bottom: true
                visible: !hideTabs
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
