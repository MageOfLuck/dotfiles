import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: panel
    // Use the immutable name supplied by shell.qml. Looking up the window's
    // screen while its visibility changes may cause a binding loop on Wayland.
    property string assignedScreenName: ""
    readonly property bool isShown: ControlState.menu !== "" && ControlState.monitor === assignedScreenName
    required property bool tabsHovered
    required property real tabHeight
    readonly property bool fromBottom: displayedMenu === "media" || displayedMenu === "performance"
    required property real barBottom
    required property real buttonCenter
    readonly property color menuSurface: Qt.rgba(Settings.surface.r, Settings.surface.g, Settings.surface.b, 0.98)
    required property bool barHovered
    property bool entered: false
    property string displayedMenu: ""
    readonly property bool pointerInside: (fromBottom ? tabsHovered : barHovered) || menuHover.hovered || ControlState.popupHovered
                                          || (displayedMenu === "tray" && !!menuLoader.item && !!menuLoader.item.popupOpen)
    onPointerInsideChanged: if (isShown && pointerInside) entered = true
    Timer {
        interval: Settings.menuLeaveDelay
        running: panel.isShown && panel.entered && !panel.pointerInside
        onTriggered: ControlState.close()
    }
    visible: panel.isShown || reveal.progress > 0
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "edge-control-menu"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: panel.isShown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    // Leave the strip's input region available for switching menus.
    mask: Region {
        x: 0
        y: panel.barBottom
        width: panel.isShown ? panel.width : 0
        height: Math.max(0, panel.height - panel.barBottom - panel.tabHeight)
    }
    MouseArea {
        anchors.fill: parent
        onClicked: ControlState.close()
    }
    // The material outside each quarter circle joins the vertical menu edge
    // tangentially to the horizontal underside of the bar.
    component Shoulder: Canvas {
        id: shoulder
        required property bool leftSide
        width: 24
        height: width
        required property color fill
        onFillChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            if (!leftSide) {
                ctx.translate(width, 0)
                ctx.scale(-1, 1)
            }
            ctx.beginPath()
            ctx.moveTo(0, 0)
            ctx.lineTo(width, 0)
            ctx.lineTo(width, height)
            ctx.arc(0, height, width, 0, -Math.PI / 2, true)
            ctx.closePath()
            ctx.fillStyle = fill
            ctx.fill()
        }
    }
    Item {
        visible: !panel.fromBottom
        x: reveal.x - leftShoulder.width
        y: reveal.y
        width: reveal.width + leftShoulder.width + rightShoulder.width
        height: Math.min(leftShoulder.height, reveal.height)
        clip: true
        Shoulder { id: leftShoulder; leftSide: true; fill: panel.menuSurface }
        Shoulder { id: rightShoulder; leftSide: false; fill: panel.menuSurface; anchors.right: parent.right }
    }
    Item {
        id: reveal
        width: Math.min(Settings.menuWidth, panel.width - 24)
        readonly property var menuHeights: ({
                audio: 610,
                tray: 420,
                bluetooth: 490,
                network: 620,
                notifications: 620,
                clock: 530,
                dashboard: 530,
                media: 700,
                performance: 490
            })
        // Keep both drawer directions clear of the opposite edge.
        readonly property real fullHeight: {
            const limit = Math.min(panel.height - panel.barBottom - panel.tabHeight - 12, menuHeights[panel.displayedMenu] || 520)
            if ((panel.displayedMenu === "tray" || panel.fromBottom)
                    && menuLoader.item && menuLoader.item.implicitHeight > 0) {
                const chrome = 32 + header.implicitHeight + 1 + 2 * menuColumn.spacing
                return Math.max(0, Math.min(limit, chrome + menuLoader.item.implicitHeight + 4))
            }
            return Math.max(0, limit)
        }
        x: Math.max(0, Math.min(panel.width - width, panel.buttonCenter - width / 2))
        y: panel.fromBottom ? panel.height - panel.tabHeight - height : panel.barBottom
        height: fullHeight * progress
        clip: true
        HoverHandler { id: menuHover }
        property real progress: 0
        NumberAnimation {
            id: slide
            target: reveal
            property: "progress"
            duration: Settings.animationDuration
        }
        readonly property string activeMenu: panel.isShown ? ControlState.menu : ""
        onActiveMenuChanged: {
            const switching = activeMenu !== "" && reveal.progress > 0
                              && panel.displayedMenu !== activeMenu
            slide.stop()
            if (activeMenu) {
                reveal.progress = 0
                panel.displayedMenu = activeMenu
                panel.entered = panel.pointerInside
            }
            slide.to = activeMenu ? 1 : 0
            slide.from = reveal.progress
            slide.easing.type = switching ? Easing.InOutSine
                              : activeMenu ? Easing.OutCubic : Easing.InCubic
            slide.start()
        }
        Rectangle {
            width: parent.width
            height: reveal.fullHeight
            topLeftRadius: panel.fromBottom ? 24 : 0
            topRightRadius: topLeftRadius
            bottomLeftRadius: 22
            bottomRightRadius: 22
            color: panel.menuSurface
            MouseArea {
                anchors.fill: parent
                onClicked: {}
            }
            ColumnLayout {
                id: menuColumn
                anchors {
                    fill: parent
                    margins: 16
                }
                spacing: 12
                focus: panel.isShown
                Keys.onEscapePressed: ControlState.close()
                RowLayout {
                    id: header
                    Layout.fillWidth: true
                    Rectangle {
                        implicitWidth: 5
                        implicitHeight: 20
                        radius: 3
                        color: panel.displayedMenu === "performance" ? "#8edcd3" : "#c6adff"
                    }
                    Label {
                        font.family: Settings.fontFamily
                        text: panel.displayedMenu === "dashboard" ? "System" : panel.displayedMenu === "tray" ? "System tray" : panel.displayedMenu.charAt(0).toUpperCase() + panel.displayedMenu.slice(1)
                        color: Settings.foreground
                        font.pixelSize: 19
                        font.bold: true
                        Layout.fillWidth: true
                    }
                    MenuButton {
                        text: "×"
                        hint: "Close menu (Esc)"
                        compact: true
                        onClicked: ControlState.close()
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: Settings.borderColor
                }
                Loader {
                    id: menuLoader
                    Layout.minimumHeight: 0
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    active: panel.visible
                    property string displayedSection: panel.displayedMenu
                    source: panel.displayedMenu === "performance" ? "PerformanceMenu.qml" : panel.displayedMenu === "tray" ? "TrayMenu.qml" : panel.displayedMenu === "audio" ? "AudioMenu.qml" : panel.displayedMenu === "bluetooth" ? "BluetoothMenu.qml" : panel.displayedMenu === "network" ? "NetworkMenu.qml" : panel.displayedMenu === "notifications" ? "NotificationMenu.qml" : "ExtrasMenu.qml"
                }
            }
        }
    }
}
