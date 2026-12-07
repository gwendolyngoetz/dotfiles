import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io

// Application launcher.
//
// Toggle with: qs ipc call launcher toggle
// sway floats it via: for_window [app_id="quickshell" title="launcher"] floating enable, border none
FloatingWindow {
    id: win

    readonly property int shadowMargin: 48   // transparent, around the launcher
    readonly property int windowWidth: 900 + 2 * shadowMargin
    readonly property int windowHeight: 555 + 2 * shadowMargin

    title: "launcher"
    visible: false
    color: "transparent"
    implicitWidth: windowWidth
    implicitHeight: windowHeight
    minimumSize: Qt.size(windowWidth, windowHeight)
    maximumSize: Qt.size(windowWidth, windowHeight)

    function show() {
        win.visible = true;
        view.reset();
    }

    function hide() {
        win.visible = false;
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void { win.visible ? win.hide() : win.show(); }
        function show(): void { win.show(); }
        function hide(): void { win.hide(); }
    }

    // the shadow looks like outside, so a click on it closes too
    MouseArea {
        anchors.fill: parent
        onPressed: win.hide()
    }

    RectangularShadow {
        anchors.fill: view
        radius: view.radius
        offset.y: 8
        blur: 40
        color: Qt.rgba(0, 0, 0, 0.5)
    }

    LauncherView {
        id: view
        anchors.fill: parent
        anchors.margins: win.shadowMargin
        onAccepted: win.hide()
        onDismissed: win.hide()
    }
}
