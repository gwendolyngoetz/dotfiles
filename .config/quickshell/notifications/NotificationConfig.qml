pragma Singleton
import QtQuick
import Quickshell
import qs

// Where notifications appear, how long they stay, and the per-app rules. Colors and fonts are in Theme.
Singleton {
    id: root

    readonly property string monitor: Config.leftOutput   // output they appear on; first screen when absent

    // geometry: top-right corner
    readonly property int width: 420
    readonly property int offsetX: 16
    readonly property int offsetY: 16 + (Config.oldBar ? Config.barHeight : 0)
    readonly property int spacing: 10
    readonly property int shadowMargin: 48   // room for the shadow left of and below the cards

    // longer text is cut off
    readonly property int maxTitleLines: 2
    readonly property int maxBodyLines: 8

    // seconds on screen, indexed by NotificationUrgency (low, normal, critical); 0 never expires
    readonly property list<int> timeouts: [10, 10, 0]

    readonly property int snoozeMinutes: 10

    // per-app overrides, matched against the app name: `tile` is the color behind its letters,
    // `skipDisplay` never shows it
    readonly property var rules: [
        { app: /^solaar$/i, skipDisplay: true },
        { app: /^slack$/i, tile: "#7A3F6C" },
        { app: /^(microsoft teams|teams-for-linux)/i, tile: "#4A5FB0" },
    ]

    function rule(appName) {
        return root.rules.find(r => r.app.test(appName)) ?? {};
    }

    // the initials of the first two words, without the vendor: "Microsoft Teams - Preview" is Tp
    function letters(appName) {
        const words = appName.replace(/^microsoft\s+/i, "").split(/[\s\-_.]+/).filter(w => w !== "");
        return (words[0]?.[0] ?? "?").toUpperCase() + (words[1]?.[0] ?? "").toLowerCase();
    }
}
