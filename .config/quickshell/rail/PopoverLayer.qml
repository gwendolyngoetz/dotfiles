pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.services

// Shows the open popover beside the rail. While one is open, every screen is covered by a
// transparent layer that closes it on an outside click; the one beside the rail also takes the
// keyboard, so the Vault can be typed into and Escape closes any of them.
Scope {
    id: root

    required property ShellScreen railScreen

    // `qs ipc call vault toggle`, bound to $mod+v and $mod+c in the sway config
    IpcHandler {
        target: "vault"

        function toggle(): void { Popovers.toggle("vault"); }
        function show(): void { Popovers.show("vault"); }
        function hide(): void { if (Popovers.current === "vault") Popovers.close(); }
    }

    IpcHandler {
        target: "controls"

        function toggle(): void { Popovers.toggle("controls"); }
        function show(): void { Popovers.show("controls"); }
        function hide(): void { if (Popovers.current === "controls") Popovers.close(); }
    }

    // a popover left open would keep the keyboard from the workspace just switched to
    Connections {
        target: I3

        function onFocusedWorkspaceChanged() {
            Popovers.close();
        }
    }

    Component {
        id: vault
        VaultPopover {}
    }

    Component {
        id: controls
        ControlsPopover {}
    }

    Component {
        id: tray
        TrayPopover {}
    }

    Variants {
        model: Popovers.current === "" ? [] : Quickshell.screens

        delegate: PanelWindow {
            id: layer

            required property ShellScreen modelData

            readonly property bool besideRail: modelData === root.railScreen

            screen: modelData
            color: "transparent"

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            // beside the rail, not over it: its buttons have to stay clickable
            exclusionMode: besideRail ? ExclusionMode.Normal : ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell:popover"
            WlrLayershell.keyboardFocus: besideRail ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                onPressed: Popovers.close()
            }

            FocusScope {
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: Popovers.close()

                Loader {
                    id: loader

                    // rail buttons below the popover's own
                    readonly property int buttonsBelow: ["tray", "controls", "vault"].indexOf(Popovers.current)

                    // the bottom edge lines up with the button's; the tray strip is centered on its button
                    readonly property real buttonBottom: Theme.railButtonMargin
                        + Math.max(0, buttonsBelow) * (Theme.buttonSize + Theme.railButtonSpacing)

                    active: layer.besideRail
                    focus: true
                    x: 10 - Theme.windowGap   // 10px from the rail; the layer starts after the gap
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: buttonBottom
                        - (Popovers.current === "tray" ? (height - Theme.buttonSize) / 2 : 0)
                    sourceComponent: ({ vault, controls, tray })[Popovers.current] ?? null
                }
            }
        }
    }
}
