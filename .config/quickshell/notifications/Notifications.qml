pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs
import qs.notifications

// Notification daemon: a layer-shell overlay in the top-right corner of NotificationConfig.monitor with
// a card per app, critical ones first, then the newest. Only one daemon can own
// org.freedesktop.Notifications, so dunst must not be running.
PanelWindow {
    id: root

    // everything that is not snoozed, in display order; ids only go up
    readonly property var open: entries.instances
        .filter(e => e.notification && !e.snoozed)
        .sort((a, b) => b.notification.urgency - a.notification.urgency || b.notification.id - a.notification.id)

    // the newest of each group
    readonly property var cards: open.filter((e, i) => open.findIndex(o => o.group === e.group) === i)

    function closeAll() {
        for (const n of root.open.map(e => e.notification)) n.dismiss();
    }

    screen: Quickshell.screens.find(s => s.name === NotificationConfig.monitor) ?? Quickshell.screens[0] ?? null

    anchors.top: true
    anchors.right: true
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:notifications"

    visible: root.cards.length > 0
    color: "transparent"
    implicitWidth: NotificationConfig.width + NotificationConfig.offsetX + NotificationConfig.shadowMargin
    implicitHeight: NotificationConfig.offsetY + stack.height + NotificationConfig.shadowMargin
        + (clearAll.visible ? NotificationConfig.spacing + clearAll.height : 0)

    // clicks on the shadow go to the window below
    mask: Region {
        item: stack

        Region { item: clearAll.visible ? clearAll : null }
    }

    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        imageSupported: true

        // untracked notifications are discarded
        onNotification: n => n.tracked = !NotificationConfig.rule(n.appName).skipDisplay
    }

    Variants {
        id: entries
        model: server.trackedNotifications.values

        delegate: NotificationEntry {
            id: entry
            shown: root.cards.includes(entry)
        }
    }

    Column {
        id: stack
        x: NotificationConfig.shadowMargin
        y: NotificationConfig.offsetY
        width: NotificationConfig.width
        spacing: NotificationConfig.spacing

        Repeater {
            // ScriptModel diffs by object identity, so cards survive a re-sort or a close
            model: ScriptModel { values: root.cards }

            delegate: NotificationCard {
                required property NotificationEntry modelData

                entry: modelData
                earlier: root.open.filter(e => e.group === modelData?.group).length - 1
                onCloseAll: root.closeAll()
            }
        }
    }

    TextButton {
        id: clearAll
        visible: root.open.length > 1
        anchors.right: stack.right
        anchors.top: stack.bottom
        anchors.topMargin: NotificationConfig.spacing
        background: Theme.toast
        hoverBackground: Theme.toastRaised
        border.width: 1
        border.color: Theme.toastBorder
        textColor: Theme.text
        text: "Clear all"
        onClicked: root.closeAll()
    }
}
