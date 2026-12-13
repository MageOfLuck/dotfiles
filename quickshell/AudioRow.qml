import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire

ColumnLayout {
    id: row
    required property var node
    property bool device: false
    property string title: ""
    property bool childStream: false
    property bool expanded: false
    signal toggleRequested()
    property var members: node ? [node] : []
    readonly property var activeNodes: members.filter(n => n && n.ready && n.audio)
    readonly property bool ready: !!(node && node.ready && node.audio)
    readonly property bool allMuted: ready && activeNodes.every(n => n.audio.muted)
    readonly property real level: activeNodes.reduce((v, n) => Math.max(v, n.audio.volume), 0)
    property var mix: []
    function adjust(target) {
        const list = activeNodes
        const peak = level
        // Retain the last balance across a drag through zero.
        if (peak > 0)
            mix = list.map(n => n.audio.volume / peak)
        const ratios = mix
        list.forEach((n, i) => {
            n.audio.volume = target * (ratios.length === list.length ? ratios[i] : 1)
        })
    }
    Layout.fillWidth: true
    spacing: 4
    PwObjectTracker {
        objects: [row.node]
    }
    RowLayout {
        Layout.fillWidth: true
        MenuButton {
            visible: row.members.length > 1
            compact: true
            selected: row.expanded
            text: (row.expanded ? "▾ " : "▸ ") + row.members.length
            hint: (row.expanded ? "Collapse " : "Expand ") + row.title
            onClicked: row.toggleRequested()
        }
        Image {
            visible: !row.device && !row.childStream && row.members.length < 2
            Layout.preferredWidth: 24
            Layout.preferredHeight: 24
            source: row.ready ? Quickshell.iconPath(row.node.properties["application.icon-name"] || "audio-x-generic", true) : ""
            fillMode: Image.PreserveAspectFit
        }
        Label {
            font.family: Settings.fontFamily
            Layout.fillWidth: true
            color: Settings.foreground
            textFormat: Text.PlainText
            text: row.title ? row.title : !row.node ? "No device" : (row.ready && !row.device ? row.node.properties["application.name"] || row.node.description || row.node.name : row.node.description || row.node.name)
            elide: Text.ElideRight
        }
        Label {
            font.family: Settings.fontFamily
            color: Settings.muted
            text: row.ready ? Math.round(row.level * 100) + "%" : "—"
            Layout.preferredWidth: 40
            horizontalAlignment: Text.AlignRight
        }
        MenuButton {
            text: row.allMuted ? "Unmute" : "Mute"
            enabled: !!row.ready
            compact: row.childStream
            onClicked: {
                const mute = !row.allMuted
                row.activeNodes.forEach(n => { n.audio.muted = mute })
            }
        }
    }
    SleekSlider {
        Layout.fillWidth: true
        from: 0
        to: 1
        stepSize: 0.01
        enabled: !!row.ready
        value: row.level
        onMoved: if (row.ready)
            row.adjust(value)
        palette.highlight: Settings.purple
    }
}
