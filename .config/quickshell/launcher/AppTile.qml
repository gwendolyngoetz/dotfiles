import QtQuick
import qs
import qs.widgets

// Two letters of the app's name on a colored tile; the color is picked by the name, so it never changes
Rectangle {
    id: root

    required property string name
    property int size: 28

    // "DB Browser" is DB, "Delta" is De
    readonly property string letters: {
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
    radius: size >= 48 ? 12 : 8
    color: Theme.appTiles[hash % Theme.appTiles.length]

    BodyText {
        anchors.centerIn: parent
        color: "white"
        font.pixelSize: root.size >= 48 ? 17 : 11
        font.weight: Font.Bold
        text: root.letters
    }
}
