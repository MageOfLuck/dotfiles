import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Button {
    id: control
    property bool primary: false
    implicitWidth: primary ? 56 : 44
    implicitHeight: implicitWidth
    Layout.alignment: Qt.AlignVCenter
    padding: 0
    hoverEnabled: true
    Accessible.name: text
    opacity: enabled ? 1 : 0.38
    scale: down ? 0.93 : 1
    Behavior on scale { NumberAnimation { duration: 90 } }
    background: Rectangle {
        radius: width / 2
        color: control.primary ? (control.hovered ? Settings.purple : Settings.elevated)
                               : (control.hovered ? Settings.hoverSurface : Settings.surface)
        border.color: control.visualFocus ? Settings.foreground : (control.primary ? "transparent" : Settings.borderColor)
        Behavior on color { ColorAnimation { duration: 110 } }
    }
    contentItem: Item {
        Canvas {
            anchors.centerIn: parent
            width: control.primary ? 26 : 22
            height: width
            property string action: control.text
            property color ink: Settings.foreground
            onActionChanged: requestPaint()
            onInkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d")
                ctx.reset()
                ctx.scale(width / 24, height / 24)
                ctx.fillStyle = ink
                if (action === "Pause") {
                    ctx.fillRect(5, 4, 5, 16)
                    ctx.fillRect(14, 4, 5, 16)
                    return
                }
                if (action === "Previous") {
                    ctx.translate(24, 0)
                    ctx.scale(-1, 1)
                }
                const play = action === "Play"
                if (!play) ctx.fillRect(17, 4, 3, 16)
                ctx.beginPath()
                ctx.moveTo(play ? 6 : 4, 4)
                ctx.lineTo(play ? 20 : 16, 12)
                ctx.lineTo(play ? 6 : 4, 20)
                ctx.closePath()
                ctx.fill()
            }
        }
    }
}
