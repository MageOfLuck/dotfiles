import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

MenuView {
    id: view
    clip: true
    implicitHeight: body.implicitHeight
    property var stats: ({})
    Process {
        command: ["python3", "-S", Quickshell.shellDir + "/performance.py"]
        running: ControlState.menu === "performance" && view.visible
        stdout: SplitParser {
            onRead: line => {
                try { view.stats = JSON.parse(line) }
                catch (error) { console.warn("Performance:", error) }
            }
        }
    }

    component Metric: MenuCard {
        id: metric
        required property string title
        required property color accent
        property var temperature
        property var capacity
        property var usage: capacity && capacity[1] ? Math.round(100 * capacity[0] / capacity[1]) : null
        RowLayout {
            Layout.fillWidth: true
            Label {
                text: metric.title
                font.family: Settings.fontFamily
                font.bold: true
                font.pixelSize: 15
                color: Settings.foreground
                Layout.fillWidth: true
            }
            Label {
                color: Settings.muted
                font.family: Settings.fontFamily
                text: metric.capacity ? (metric.capacity[0] / 1073741824).toFixed(1) + " / "
                    + (metric.capacity[1] / 1073741824).toFixed(1) + " GiB"
                    : metric.temperature != null ? metric.temperature.toFixed(1) + " °C" : "—"
            }
            Label {
                Layout.preferredWidth: 58
                horizontalAlignment: Text.AlignRight
                text: metric.usage != null ? metric.usage + "%" : "—"
                font.family: Settings.fontFamily
                font.pixelSize: 17
                font.bold: true
                color: metric.accent
            }
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 7
            color: Settings.borderColor
            radius: height / 2
            Rectangle {
                height: parent.height
                radius: parent.radius
                width: parent.width * Math.min(1, Math.max(0, (metric.usage || 0) / 100))
                color: metric.accent
                Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
            }
        }
    }
    ColumnLayout {
        id: body
        width: view.availableWidth
        spacing: 10
        Metric {
            title: "GPU"
            accent: "#8edcd3"
            usage: view.stats.gpu
            temperature: view.stats.gpuTemp
        }
        Metric {
            title: "CPU"
            accent: "#c6adff"
            usage: view.stats.cpu
            temperature: view.stats.cpuTemp
        }
        Metric {
            title: "Storage  /"
            accent: "#f2c38b"
            capacity: view.stats.storage
        }
        Metric {
            title: "RAM"
            accent: "#9cc5ff"
            capacity: view.stats.ram
        }
    }
}
