import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray

MenuView {
    id: view
    clip: true
    implicitHeight: list.implicitHeight
    property var activeRow: null
    // A platform menu takes the pointer grab. Give the panel time to
    // receive its hover events again before its leave timer can run.
    readonly property bool nativeMenuOpen: !!activeRow && activeRow.menuVisible
    readonly property bool popupOpen: nativeMenuOpen || handoff.running
    Timer {
        id: handoff
        interval: 300
    }

    // A native popup can replay the dismissing press to the button below.
    // Block only that press, including a release after a long mouse hold.
    Timer {
        id: dismissPress
        interval: 100
    }
    function finishMenu(row) {
        if (activeRow !== row) return
        handoff.restart()
        dismissPress.restart()
        activeRow = null
    }

    ColumnLayout {
        id: list
        width: view.availableWidth
        spacing: 8
        Label {
            visible: apps.count === 0
            Layout.fillWidth: true
            Layout.topMargin: 24
            horizontalAlignment: Text.AlignHCenter
            font.family: Settings.fontFamily
            color: Settings.muted
            text: "No applications in the tray"
        }
        Repeater {
            id: apps
            model: SystemTray.items
            delegate: Rectangle {
                id: row
                required property var modelData
                readonly property bool menuVisible: appMenu.visible
                Layout.fillWidth: true
                implicitHeight: 52
                radius: 16
                color: menuVisible ? Settings.elevated : action.hovered ? Settings.hoverSurface : Settings.sectionSurface
                border.color: action.visualFocus ? Settings.foreground : Settings.borderColor

                function openMenu() {
                    if (!modelData.hasMenu) return
                    view.activeRow = row
                    appMenu.open()
                }
                QsMenuAnchor {
                    id: appMenu
                    menu: row.modelData.menu
                    anchor.item: row
                    anchor.edges: Edges.Bottom | Edges.Right
                    anchor.gravity: Edges.Bottom | Edges.Left
                    onClosed: view.finishMenu(row)
                }
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 9
                    spacing: 8
                    Button {
                        id: action
                        property bool dismissal: false
                        onPressed: dismissal = view.nativeMenuOpen || dismissPress.running
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        hoverEnabled: true
                        padding: 0
                        text: row.modelData.title || row.modelData.tooltipTitle || row.modelData.id || "Application"
                        Accessible.name: text
                        background: Item {}
                        contentItem: RowLayout {
                            spacing: 12
                            Item {
                                implicitWidth: 26
                                implicitHeight: 26
                                Image {
                                    id: appIcon
                                    anchors.fill: parent
                                    source: row.modelData.icon
                                    sourceSize: Qt.size(52, 52)
                                    fillMode: Image.PreserveAspectFit
                                }
                                Label {
                                    anchors.centerIn: parent
                                    visible: appIcon.status !== Image.Ready
                                    text: action.text.charAt(0).toUpperCase()
                                    color: Settings.foreground
                                    font.bold: true
                                }
                            }
                            Label {
                                Layout.fillWidth: true
                                text: action.text
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                font.family: Settings.fontFamily
                                font.pixelSize: 14
                                color: Settings.foreground
                            }
                        }
                        onClicked: {
                            if (dismissal || dismissPress.running) return
                            if (row.modelData.onlyMenu) row.openMenu()
                            else row.modelData.activate()
                        }
                    }
                    MenuButton {
                        visible: row.modelData.hasMenu
                        text: "⋯"
                        hint: "Menu for " + action.text
                        compact: true
                        property bool dismissal: false
                        onPressed: dismissal = view.nativeMenuOpen || dismissPress.running
                        onClicked: if (!dismissal && !dismissPress.running) row.openMenu()
                    }
                }
                TapHandler {
                    acceptedButtons: Qt.RightButton | Qt.MiddleButton
                    onTapped: (point, button) => {
                        if (dismissPress.running || view.nativeMenuOpen) return
                        if (button === Qt.MiddleButton) row.modelData.secondaryActivate()
                        else row.openMenu()
                    }
                }
            }
        }
    }
}
