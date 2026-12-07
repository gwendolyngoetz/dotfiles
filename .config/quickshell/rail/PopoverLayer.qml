pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.services

// Shows the open popover attached to the rail. While one is open, every screen is covered by a
// transparent layer that closes it on an outside click; the one beside the rail also takes the
// keyboard, so the Vault can be typed into and Escape closes any of them.
Scope {
    id: root

    required property ShellScreen railScreen

    // `qs ipc call vault toggle`, the same for controls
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
        id: volume
        VolumePopover {}
    }

    Component {
        id: controls
        ControlsPopover {}
    }

    Component {
        id: tray
        TrayPopover {}
    }

    Component {
        id: spotify
        SpotifyPopover {}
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

            // beside the rail its buttons have to stay clickable, so only its border is covered
            exclusionMode: ExclusionMode.Ignore
            margins.left: besideRail ? Theme.railWidth - 1 : 0
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell:popover"

            // not while the Vault runs pass: gpg may ask for the passphrase, and pinentry needs the keyboard
            WlrLayershell.keyboardFocus: besideRail && !Vault.busy ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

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
                    readonly property int buttonsBelow: ["tray", "controls", "volume", "vault"].indexOf(Popovers.current)

                    active: layer.besideRail
                    focus: true

                    // level with the bottom of its button, or the top of the Spotify tile
                    readonly property real lowestY: parent.height - height - Theme.railButtonMargin
                    y: Popovers.current === "spotify" ? Math.min(Popovers.spotifyY, lowestY)
                        : lowestY - Math.max(0, buttonsBelow) * (Theme.buttonSize + Theme.railButtonSpacing)

                    sourceComponent: ({ vault, volume, controls, tray, spotify })[Popovers.current] ?? null
                }
            }
        }
    }
}
