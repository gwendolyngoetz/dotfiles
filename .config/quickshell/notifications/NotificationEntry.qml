import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.notifications

// The state of one open notification that outlives its card: age, time left and snooze
Scope {
    id: root

    required property Notification modelData
    required property bool shown   // has a card; the timeout only runs while it does

    readonly property Notification notification: modelData
    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical

    // notifications with the same key share a card; critical ones never do
    readonly property string group: critical ? `${notification.id}` : `${notification?.urgency} ${notification?.appName}`

    // seconds; the client's when it set one (in ms, whatever Quickshell's docs say), else the urgency's; 0 never
    readonly property real timeout: {
        if (!root.notification) return 0;
        if (root.notification.expireTimeout >= 0) return root.notification.expireTimeout / 1000;
        return NotificationConfig.timeouts[root.notification.urgency];
    }

    property real shownFor: 0   // seconds
    readonly property real timeLeft: timeout > 0 ? Math.max(0, 1 - shownFor / timeout) : 0   // 1 to 0

    readonly property double arrived: Date.now()
    property int minutes: 0
    readonly property string age: minutes < 1 ? "now"
        : minutes < 60 ? `${minutes}m`
        : minutes < 24 * 60 ? `${Math.floor(minutes / 60)}h`
        : `${Math.floor(minutes / (24 * 60))}d`

    readonly property alias snoozed: snoozeTimer.running

    function snooze() {
        snoozeTimer.start();
    }

    Timer {
        id: snoozeTimer
        interval: NotificationConfig.snoozeMinutes * 60 * 1000
    }

    Timer {
        interval: 50
        repeat: true
        running: root.shown && root.timeout > 0

        onTriggered: {
            root.shownFor += interval / 1000;
            if (root.shownFor < root.timeout) return;

            stop();
            root.notification.expire();
        }
    }

    Timer {
        interval: 60 * 1000
        repeat: true
        running: true
        onTriggered: root.minutes = Math.round((Date.now() - root.arrived) / interval)
    }
}
