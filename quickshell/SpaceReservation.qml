import QtQuick
import Quickshell
import Quickshell.Wayland

// A separate input-transparent surface reserves a fixed bar height. The menu
// overlay can grow to screen height without changing the reserved space.
PanelWindow {
    id: reservation
    property bool bottom: false
    visible: ControlState.reserveSpace
    anchors {
        top: !reservation.bottom
        bottom: reservation.bottom
        left: true
        right: true
    }
    implicitHeight: bottom ? Math.max(1, Settings.bottomTabHeight) : Settings.barHeight
    exclusiveZone: implicitHeight
    exclusionMode: ExclusionMode.Normal
    color: "transparent"
    mask: Region {}
    WlrLayershell.namespace: bottom ? "edge-control-bottom-reservation" : "edge-control-reservation"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
}
