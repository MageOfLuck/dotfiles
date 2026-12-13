import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: tabs
    anchors.bottom: true
    implicitHeight: Math.max(1, Settings.bottomTabHeight)
    implicitWidth: row.implicitWidth
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "edge-control-tabs"
    readonly property bool hovered: tracker.hovered
    // The layer surface is centered on its monitor. Use the laid-out
    // delegate so changes to spacing, width and order are tracked.
    function centerOffset(menuName) {
        for (let i = 0; i < buttons.count; ++i) {
            const item = buttons.itemAt(i)
            if (item && item.modelData === menuName)
                return row.x + item.x + item.width / 2 - tabs.width / 2
        }
        return 0
    }

    HoverHandler { id: tracker }
    Row {
        id: row
        spacing: 120
        Repeater {
            id: buttons
            model: ["media", "performance"]
            delegate: Rectangle {
                id: tab
                required property string modelData
                readonly property bool selected: ControlState.menu === modelData && ControlState.monitor === tabs.screen.name
                width: 420
                height: tabs.implicitHeight
                topLeftRadius: Math.min(height, 8)
                topRightRadius: topLeftRadius
                color: selected ? Settings.surface : pointer.containsMouse ? Settings.hoverSurface : Settings.sectionSurface
                Behavior on color { ColorAnimation { duration: 110 } }
                Rectangle {
                    anchors.centerIn: parent
                    width: tab.selected || pointer.containsMouse ? 58 : 34
                    height: Math.min(3, tab.height)
                    radius: height / 2
                    color: tab.modelData === "media" ? '#ad8aff' : "#ad8aff"
                    Behavior on width { NumberAnimation { duration: 140 } }
                }
                MouseArea {
                    id: pointer
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: ControlState.open(tab.modelData, tabs.screen.name)
                }
                Timer {
                    running: pointer.containsMouse && !tab.selected
                    interval: Settings.menuHoverDelay
                    onTriggered: ControlState.open(tab.modelData, tabs.screen.name)
                }
            }
        }
    }
}
