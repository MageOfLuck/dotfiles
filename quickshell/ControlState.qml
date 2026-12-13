pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

QtObject {
    id: root
    property string menu: ""
    readonly property bool bottomMenu: menu === "media" || menu === "performance"
    property string monitor: ""
    property bool popupHovered: false
    property bool dnd: false
    property bool reserveSpace: Settings.reserveSpace
    property var notificationHub: null
    property var stats: ({})
    property var panels: ["tray", "audio", "bluetooth", "network", "notifications", "clock", "dashboard", "media", "performance"]
    function open(name, screenName) {
        if (panels.indexOf(name) < 0)
            return;
        monitor = screenName || (Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "");
        if (!monitor && Quickshell.screens.length)
            monitor = Quickshell.screens[0].name;
        menu = name;
    }
    function toggle(name, screenName) {
        const target = screenName || (Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "");
        if (menu === name && monitor === target)
            close();
        else
            open(name, target);
    }
    function close() {
        menu = "";
    }
    function run(command) {
        Quickshell.execDetached(["sh", "-c", command]);
    }
}
