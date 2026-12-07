import QtQuick
import Quickshell
import Quickshell.Widgets
import qs

// The app's icon, or two letters of its name on a colored tile when there is none. Unless overridden,
// the color is picked by the name, so it never changes.
Rectangle {
    id: root

    required property string name
    property string icon: ""   // a name from the icon theme or an absolute path, as in desktop entries
    property int size: 28

    readonly property bool hasIcon: image.status === Image.Ready

    // "DB Browser" is DB, "Delta" is De
    property string letters: {
        const word = name.trim().split(/\s+/)[0];
        return word.length <= 2 ? word : word[0].toUpperCase() + word[1].toLowerCase();
    }

    readonly property int hash: {
        let h = 0;
        for (const c of name) h = (h * 31 + c.codePointAt(0)) % 65521;
        return h;
    }

    implicitWidth: size
    implicitHeight: size
    radius: size >= 48 ? 12 : size >= 36 ? 10 : 8
    color: hasIcon ? "transparent" : Theme.appTiles[hash % Theme.appTiles.length]

    // hasThemeIcon only takes the exact name; Qt otherwise cuts unknown ones at the dashes, so that
    // "no-such-app" gets the theme's "no" icon
    IconImage {
        id: image
        anchors.fill: parent
        visible: root.hasIcon
        source: root.icon.startsWith("/") ? "file://" + root.icon
            : root.icon !== "" && Quickshell.hasThemeIcon(root.icon) ? Quickshell.iconPath(root.icon)
            : ""
    }

    BodyText {
        visible: !root.hasIcon
        anchors.centerIn: parent
        color: "white"
        font.pixelSize: root.size >= 48 ? 17 : root.size >= 36 ? 13 : 11
        font.weight: Font.Bold
        text: root.letters
    }
}
