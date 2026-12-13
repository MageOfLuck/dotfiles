import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris

MenuView {
    id: view
    clip: true
    implicitHeight: body.implicitHeight
    property var selectedPlayer: null
    readonly property var player: selectedPlayer && Mpris.players.values.indexOf(selectedPlayer) >= 0 ? selectedPlayer : (Mpris.players.values.length ? Mpris.players.values[0] : null)
    property date month: new Date(new Date().getFullYear(), new Date().getMonth(), 1)
    readonly property var stats: ControlState.stats
    property string confirmAction: ""
    function timeString(s) {
        const seconds = Math.max(0, Math.floor(s || 0));
        return Math.floor(seconds / 60) + ":" + String(seconds % 60).padStart(2, "0");
    }
    SystemClock {
        id: now
        precision: SystemClock.Seconds
    }
    // This loader is reused across sections. Reset transient UI on switch.
    property string section: displayedSection
    onSectionChanged: {
        confirmAction = ""
        if (contentItem) contentItem.contentY = 0
    }
    Timer {
        interval: 1000
        repeat: true
        running: displayedSection === "media" && !!view.player && view.player.isPlaying && view.player.positionSupported
        onTriggered: if (view.player) view.player.positionChanged()
    }
    ColumnLayout {
        id: body
        width: view.availableWidth
        spacing: 12
        ColumnLayout {
            visible: displayedSection === "dashboard"
            Layout.fillWidth: true
            spacing: 12
            SectionHeading { text: "Bar settings" }
            MenuCard {
                RowLayout {
                    Layout.fillWidth: true
                    Label {
                        font.family: Settings.fontFamily
                        text: "Reserve space for the bar"
                        color: Settings.foreground
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                    }
                    MenuButton {
                        text: ControlState.reserveSpace ? "On" : "Off"
                        selected: ControlState.reserveSpace
                        onClicked: ControlState.reserveSpace = !ControlState.reserveSpace
                    }
                }
            }
            SectionHeading { text: "System information" }
            MenuCard {
                Label {
                    font.family: Settings.fontFamily
                    color: Settings.foreground
                    text: view.stats.host || "System"
                    font.pixelSize: 19
                    font.bold: true
                }
                Label {
                    font.family: Settings.fontFamily
                    color: Settings.muted
                    text: "Uptime · " + (view.stats.uptime || "…")
                }
                Label {
                    font.family: Settings.fontFamily
                    color: Settings.muted
                    text: "Memory · " + (view.stats.memory || "…")
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }
            }
            SectionHeading { text: "Session & power" }
            MenuCard {
                Flow {
                    Layout.fillWidth: true
                    spacing: 7
                    MenuButton {
                        text: "Lock"
                        leadingIcon: String.fromCodePoint(0xF033E) // nf-md-lock
                        onClicked: { ControlState.run(Settings.lockCommand); ControlState.close(); }
                    }
                    MenuButton {
                        text: "Suspend"
                        leadingIcon: String.fromCodePoint(0xF04B2) // nf-md-sleep
                        onClicked: view.confirmAction = "suspend"
                    }
                    MenuButton {
                        text: "Log out"
                        leadingIcon: String.fromCodePoint(0xF0343) // nf-md-logout
                        onClicked: view.confirmAction = "logout"
                    }
                    MenuButton {
                        text: "Reboot"
                        leadingIcon: String.fromCodePoint(0xF0709) // nf-md-restart
                        onClicked: view.confirmAction = "reboot"
                    }
                    MenuButton {
                        text: "Shutdown"
                        leadingIcon: String.fromCodePoint(0xF0425) // nf-md-power
                        onClicked: view.confirmAction = "poweroff"
                    }
                }
                RowLayout {
                    visible: view.confirmAction !== ""
                    Layout.fillWidth: true
                    Label {
                        font.family: Settings.fontFamily
                        color: Settings.foreground
                        text: "Confirm " + (view.confirmAction === "poweroff" ? "shutdown" : view.confirmAction) + "?"
                        Layout.fillWidth: true
                    }
                    MenuButton {
                        text: "Yes"
                        onClicked: {
                            ControlState.run(view.confirmAction === "logout" ? Settings.logoutCommand : "systemctl " + view.confirmAction);
                            ControlState.close();
                        }
                    }
                    MenuButton { text: "Cancel"; onClicked: view.confirmAction = "" }
                }
            }
        }
        ColumnLayout {
            visible: displayedSection === "media"
            Layout.fillWidth: true
            spacing: 12
            SectionHeading { text: "Player" }
            SleekComboBox {
                Layout.fillWidth: true
                model: Mpris.players.values
                textRole: "identity"
                currentIndex: Mpris.players.values.indexOf(view.player)
                displayText: view.player ? view.player.identity : "No media player"
                onActivated: index => { if (index >= 0 && index < Mpris.players.values.length) view.selectedPlayer = Mpris.players.values[index]; }
            }
            MenuCard {
                Image {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: Math.min(232, view.availableWidth - 24)
                    Layout.preferredHeight: Layout.preferredWidth
                    asynchronous: true
                    sourceSize: Qt.size(464, 464)
                    visible: status === Image.Ready || status === Image.Loading
                    source: view.section === "media" && view.player ? view.player.trackArtUrl : ""
                    fillMode: Image.PreserveAspectFit
                }
                Label {
                    font.family: Settings.fontFamily
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    color: Settings.foreground
                    font.bold: true
                    font.pixelSize: 17
                    textFormat: Text.PlainText
                    horizontalAlignment: Text.AlignHCenter
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    text: view.player ? view.player.trackTitle || "Unknown track" : "No media player"
                }
                Label {
                    font.family: Settings.fontFamily
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    color: Settings.muted
                    textFormat: Text.PlainText
                    horizontalAlignment: Text.AlignHCenter
                    maximumLineCount: 1
                    elide: Text.ElideRight
                    text: view.player ? view.player.trackArtist : ""
                    visible: text.length > 0
                }
                SleekSlider {
                    Layout.fillWidth: true
                    visible: !!view.player && view.player.positionSupported && view.player.lengthSupported && view.player.length > 0
                    enabled: !!view.player && view.player.canSeek
                    from: 0
                    to: view.player && view.player.length > 0 ? view.player.length : 1
                    value: view.player ? view.player.position : 0
                    onMoved: if (view.player && view.player.canSeek) view.player.position = value
                }
                RowLayout {
                    visible: !!view.player && view.player.positionSupported && view.player.lengthSupported && view.player.length > 0
                    Layout.fillWidth: true
                    Label {
                        font.family: Settings.fontFamily
                        text: view.timeString(view.player ? view.player.position : 0)
                        color: Settings.muted
                        font.pixelSize: 11
                    }
                    Item { Layout.fillWidth: true }
                    Label {
                        font.family: Settings.fontFamily
                        text: view.timeString(view.player ? view.player.length : 0)
                        color: Settings.muted
                        font.pixelSize: 11
                    }
                }
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 16
                    MediaButton {
                        text: "Previous"
                        enabled: !!view.player && view.player.canGoPrevious
                        onClicked: view.player.previous()
                    }
                    MediaButton {
                        primary: true
                        text: view.player && view.player.isPlaying ? "Pause" : "Play"
                        enabled: !!view.player && view.player.canTogglePlaying
                        onClicked: view.player.togglePlaying()
                    }
                    MediaButton {
                        text: "Next"
                        enabled: !!view.player && view.player.canGoNext
                        onClicked: view.player.next()
                    }
                }
            }
        }
        ColumnLayout {
            visible: displayedSection === "clock"
            Layout.fillWidth: true
            spacing: 12
            MenuCard {
                Label {
                    font.family: Settings.fontFamily
                    text: Qt.formatDateTime(now.date, "h:mm:ss AP")
                    color: Settings.foreground
                    font.pixelSize: 34
                    font.bold: true
                    Layout.alignment: Qt.AlignHCenter
                }
                Label {
                    font.family: Settings.fontFamily
                    text: Qt.formatDateTime(now.date, "dddd, MMMM d, yyyy")
                    color: Settings.muted
                    Layout.alignment: Qt.AlignHCenter
                }
            }
            SectionHeading { text: "Calendar" }
            MenuCard {
                RowLayout {
                    Layout.fillWidth: true
                    MenuButton {
                        text: "‹"
                        compact: true
                        onClicked: view.month = new Date(view.month.getFullYear(), view.month.getMonth() - 1, 1)
                    }
                    Label {
                        font.family: Settings.fontFamily
                        text: Qt.formatDateTime(view.month, "MMMM yyyy")
                        color: Settings.foreground
                        font.bold: true
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                    }
                    MenuButton {
                        text: "›"
                        compact: true
                        onClicked: view.month = new Date(view.month.getFullYear(), view.month.getMonth() + 1, 1)
                    }
                }
                GridLayout {
                    columns: 7
                    columnSpacing: 1
                    rowSpacing: 4
                    Layout.fillWidth: true
                    Repeater {
                        model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                        delegate: Label {
                            font.family: Settings.fontFamily
                            required property string modelData
                            text: modelData
                            color: Settings.muted
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }
                    Repeater {
                        model: 42
                        delegate: Rectangle {
                            required property int index
                            property date day: new Date(view.month.getFullYear(), view.month.getMonth(), 1 - (view.month.getDay() + 6) % 7 + index)
                            property bool today: Qt.formatDateTime(day, "yyyy-MM-dd") === Qt.formatDateTime(now.date, "yyyy-MM-dd")
                            Layout.fillWidth: true
                            implicitHeight: 32
                            radius: 8
                            color: today ? Settings.elevated : "transparent"
                            Label {
                                font.family: Settings.fontFamily
                                anchors.centerIn: parent
                                text: parent.day.getDate()
                                color: parent.day.getMonth() === view.month.getMonth() ? Settings.foreground : Settings.muted
                                opacity: parent.day.getMonth() === view.month.getMonth() ? 1 : 0.4
                            }
                        }
                    }
                }
                MenuButton {
                    text: "Today"
                    Layout.alignment: Qt.AlignHCenter
                    onClicked: view.month = new Date(now.date.getFullYear(), now.date.getMonth(), 1)
                }
            }
        }
    }
}
