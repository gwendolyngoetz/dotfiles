pragma Singleton
import QtQuick
import Quickshell

// Which rail popover is open; there is never more than one
Singleton {
    id: root

    property string current: ""   // vault | controls | tray, or "" for none

    function toggle(name) {
        root.current = root.current === name ? "" : name;
    }

    function show(name) {
        root.current = name;
    }

    function close() {
        root.current = "";
    }
}
