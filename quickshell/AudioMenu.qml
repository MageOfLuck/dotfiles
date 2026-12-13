import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Services.Pipewire

MenuView {
    id: view
    implicitHeight: body.implicitHeight
    clip: true
    readonly property var outputs: Pipewire.nodes.values.filter(n => n.audio && !n.isStream && n.isSink)
    readonly property var inputs: Pipewire.nodes.values.filter(n => n.audio && !n.isStream && !n.isSink)
    readonly property var streams: Pipewire.nodes.values.filter(n => n.audio && n.isStream)
    PwObjectTracker { objects: view.streams }
    property var expandedKeys: []
    readonly property var groups: {
        const result = []
        for (const n of streams) {
            if (!n || !n.ready || !n.audio) continue
            const props = n.properties
            const name = props["application.name"] || props["application.process.binary"]
                         || n.description || n.name || ("Stream " + n.id)
            // Keep recording and playback controls independent.
            const key = (n.isSink ? "record:" : "play:") + name.trim().toLowerCase()
            let group = result.find(g => g.key === key)
            if (!group) {
                group = { key: key, label: name + (n.isSink ? " (input)" : ""), nodes: [] }
                result.push(group)
            }
            group.nodes.push(n)
        }
        return result
    }
    ColumnLayout {
        id: body
        width: view.availableWidth
        spacing: 12
        SectionHeading { text: "Output" }
        MenuCard {
            SleekComboBox {
                Layout.fillWidth: true
                model: view.outputs
                textRole: "description"
                currentIndex: view.outputs.indexOf(Pipewire.defaultAudioSink)
                displayText: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.description || Pipewire.defaultAudioSink.name : "No output device"
                onActivated: index => { if (index >= 0 && index < view.outputs.length) Pipewire.preferredDefaultAudioSink = view.outputs[index]; }
            }
            AudioRow { node: Pipewire.defaultAudioSink; device: true }
        }
        SectionHeading { text: "Input" }
        MenuCard {
            SleekComboBox {
                Layout.fillWidth: true
                model: view.inputs
                textRole: "description"
                currentIndex: view.inputs.indexOf(Pipewire.defaultAudioSource)
                displayText: Pipewire.defaultAudioSource ? Pipewire.defaultAudioSource.description || Pipewire.defaultAudioSource.name : "No input device"
                onActivated: index => { if (index >= 0 && index < view.inputs.length) Pipewire.preferredDefaultAudioSource = view.inputs[index]; }
            }
            AudioRow { node: Pipewire.defaultAudioSource; device: true }
        }
        SectionHeading { text: "Applications"; detail: view.streams.length + " streams" }
        Label {
            font.family: Settings.fontFamily
            visible: view.streams.length === 0
            text: "No application audio streams."
            color: Settings.muted
        }
        Repeater {
            model: view.groups
            delegate: MenuCard {
                required property var modelData
                id: card
                readonly property bool opened: modelData.nodes.length > 1
                    && view.expandedKeys.includes(modelData.key)
                AudioRow {
                    node: card.modelData.nodes[0]
                    members: card.modelData.nodes
                    title: card.modelData.label
                    expanded: card.opened
                    onToggleRequested: {
                        const key = card.modelData.key
                        view.expandedKeys = card.opened
                            ? view.expandedKeys.filter(k => k !== key)
                            : view.expandedKeys.concat([key])
                    }
                }
                Rectangle {
                    visible: card.opened
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: Settings.borderColor
                }
                Repeater {
                    model: card.opened ? card.modelData.nodes : []
                    delegate: AudioRow {
                        required property var modelData
                        required property int index
                        Layout.leftMargin: 16
                        childStream: true
                        node: modelData
                        title: (index + 1) + "  " + (ready ?
                            node.properties["media.name"] || node.properties["media.role"]
                            || node.name || "Stream" : "Stream")
                    }
                }
            }
        }
        Label {
            font.family: Settings.fontFamily
            text: "Default device changes follow WirePlumber routing policy."
            color: Settings.muted
            font.pixelSize: 11
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }
    }
}
