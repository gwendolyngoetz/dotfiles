pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Window
import Quickshell
import qs
import qs.widgets

// Launcher contents: the search field, the best three matches as cards, the others as a list below
// them, and the key hints. `currentIndex` counts through the cards and then the list.
Rectangle {
    id: root

    readonly property int maxHits: 3
    readonly property int rowHeight: 48
    readonly property int margin: 19   // beside the cards, border included

    property alias query: entry.text
    property int currentIndex: 0
    property int lastHit: 0   // the card Up returns to from the list
    property var pointer: null   // where it was last seen since opening

    readonly property bool searching: query.trim() !== ""
    readonly property var hits: entries.slice(0, maxHits)
    readonly property var others: entries.slice(maxHits)

    signal accepted()
    signal dismissed()

    // every whitespace-separated token must appear (case-insensitive) in one of
    // name, generic name, categories, keywords or comment; name matches rank
    // above matches in the other fields (exact name, then prefix, then substring)
    readonly property var entries: {
        const q = query.toLowerCase().trim();
        const tokens = q.split(/\s+/).filter(t => t !== "");

        function rank(e) {
            const name = e.name.toLowerCase();

            if (name === q) return 0;
            if (name.startsWith(q)) return 1;
            if (name.indexOf(q) >= 0) return 2;
            return 3;
        }

        const seen = new Set();
        return DesktopEntries.applications.values
            .filter(e => !e.noDisplay)
            .filter(e => {
                if (tokens.length === 0) return true;

                const fields = [e.name, e.genericName, e.comment,
                    (e.categories ?? []).join(" "), (e.keywords ?? []).join(" ")]
                    .map(f => (f ?? "").toLowerCase());

                return tokens.every(t => fields.some(f => f.indexOf(t) >= 0));
            })
            .sort((a, b) => {
                if (tokens.length > 0) {
                    const d = rank(a) - rank(b);
                    if (d !== 0) return d;
                }

                return a.name.localeCompare(b.name, undefined, { sensitivity: "base" })
                    || a.id.localeCompare(b.id);
            })
            .filter(e => {
                // Different desktop IDs can launch the same app. Match first so
                // keywords from either shortcut still find it.
                const key = JSON.stringify([e.name, e.command, e.workingDirectory, e.runInTerminal]);
                if (seen.has(key)) return false;
                seen.add(key);
                return true;
            });
    }

    function reset() {
        root.pointer = null;
        entry.text = "";
        root.selectFirst();
        entry.forceActiveFocus();
    }

    function selectFirst() {
        root.currentIndex = 0;
        root.lastHit = 0;
        // the view keeps reused rows visible across model diffs, so scroll back
        // to the top once the new model has been applied
        Qt.callLater(() => list.positionViewAtBeginning());
    }

    function select(index) {
        root.currentIndex = Math.max(0, Math.min(root.entries.length - 1, index));

        if (root.currentIndex < root.maxHits) root.lastHit = root.currentIndex;
        else list.positionViewAtIndex(root.currentIndex - root.maxHits, ListView.Contain);
    }

    // Only real pointer movement selects. Opening under a resting pointer and rows changing below it
    // report a position too.
    function hover(index, position) {
        const previous = root.pointer;
        root.pointer = position;

        if (previous !== null && (previous.x !== position.x || previous.y !== position.y))
            root.select(index);
    }

    function move(delta) {
        root.select(root.currentIndex + delta);
    }

    function moveDown() {
        if (root.currentIndex >= root.maxHits) root.move(1);
        else if (root.others.length > 0) root.select(root.maxHits);
    }

    function moveUp() {
        if (root.currentIndex > root.maxHits) root.move(-1);
        else if (root.currentIndex === root.maxHits) root.select(root.lastHit);
    }

    // Left and Right stay within the cards
    function moveSideways(delta) {
        if (root.currentIndex < root.maxHits)
            root.select(Math.min(root.maxHits - 1, root.currentIndex + delta));
    }

    function activate(index) {
        const e = root.entries[index];
        if (!e) return;

        e.execute();
        root.accepted();
    }

    onQueryChanged: selectFirst()

    // close when the window loses focus
    property bool hadFocus: false
    readonly property bool windowActive: Window.active
    onWindowActiveChanged: {
        if (windowActive) hadFocus = true;
        else if (hadFocus) { hadFocus = false; root.dismissed(); }
    }

    color: Theme.rail
    radius: Theme.panelRadius
    border.width: 1
    border.color: Theme.railBorder

    // clicks on the background are not clicks outside
    MouseArea {
        anchors.fill: parent
    }

    Item {
        id: header
        x: 1
        y: 1
        width: parent.width - 2
        height: 72

        StrokeIcon {
            x: 22
            anchors.verticalCenter: parent.verticalCenter
            name: "search"
            size: 22
            color: Theme.muted
        }

        TextInput {
            id: entry
            anchors.left: parent.left
            anchors.leftMargin: 59
            anchors.right: shortcut.left
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            focus: true
            clip: true
            color: Theme.text
            selectionColor: Theme.accent
            font.family: Theme.bodyFont
            font.pixelSize: 22

            Keys.onPressed: event => {
                const ctrl = event.modifiers & Qt.ControlModifier;

                switch (event.key) {
                case Qt.Key_Escape:
                    root.dismissed(); break;
                case Qt.Key_BracketLeft:
                case Qt.Key_G:
                    if (!ctrl) return;
                    root.dismissed(); break;
                case Qt.Key_Return:
                case Qt.Key_Enter:
                    root.activate(root.currentIndex); break;
                case Qt.Key_Down:
                    root.moveDown(); break;
                case Qt.Key_Up:
                    root.moveUp(); break;
                case Qt.Key_Left:
                    root.moveSideways(-1); break;
                case Qt.Key_Right:
                    root.moveSideways(1); break;
                case Qt.Key_Tab:
                    root.move(1); break;
                case Qt.Key_Backtab:
                    root.move(-1); break;
                case Qt.Key_N:
                    if (!ctrl) return;
                    root.move(1); break;
                case Qt.Key_P:
                    if (!ctrl) return;
                    root.move(-1); break;
                case Qt.Key_PageDown:
                    root.move(list.visibleRows); break;
                case Qt.Key_PageUp:
                    root.move(-list.visibleRows); break;
                case Qt.Key_Home:
                    if (!ctrl) return;
                    root.select(0); break;
                case Qt.Key_End:
                    if (!ctrl) return;
                    root.select(root.entries.length - 1); break;
                default:
                    return;
                }

                event.accepted = true;
            }

            BodyText {
                anchors.fill: parent
                visible: entry.text === ""
                color: Theme.placeholder
                font.pixelSize: entry.font.pixelSize
                text: "Search apps"
            }
        }

        KeyChip {
            id: shortcut
            anchors.right: parent.right
            anchors.rightMargin: 22
            anchors.verticalCenter: parent.verticalCenter
            text: "Ctrl E"
        }

        Rectangle {
            anchors.top: parent.bottom
            width: parent.width
            height: 1
            color: Theme.railBorder
        }
    }

    SmallLabel {
        x: root.margin
        y: 90
        visible: root.hits.length > 0
        text: root.searching ? "Top hits" : "Apps"
    }

    Row {
        id: cards

        readonly property real cardWidth: (width - (root.maxHits - 1) * spacing) / root.maxHits

        x: root.margin
        y: 116
        width: parent.width - 2 * root.margin
        height: 88
        spacing: 10

        Repeater {
            model: ScriptModel { values: root.hits }

            delegate: HitCard {
                required property DesktopEntry modelData
                required property int index

                width: cards.cardWidth
                name: modelData.name
                icon: modelData.icon
                current: root.currentIndex === index
                onHovered: position => root.hover(index, mapToItem(root, position))
                onClicked: root.activate(index)
            }
        }
    }

    BodyText {
        x: root.margin + 4
        y: 90
        visible: root.entries.length === 0
        color: Theme.muted
        font.pixelSize: 14
        text: "No matching apps"
    }

    SmallLabel {
        x: root.margin + 4
        y: 222
        visible: root.others.length > 0
        text: root.searching ? "Also matching" : "More apps"
    }

    ListView {
        id: list

        readonly property int visibleRows: Math.max(1, Math.floor(height / root.rowHeight))

        anchors.top: parent.top
        anchors.topMargin: 245
        anchors.bottom: footer.top
        x: root.margin - 6
        width: parent.width - 2 * x
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        keyNavigationEnabled: false
        // ScriptModel diffs by object identity, so rows that survive a keystroke are reused
        model: ScriptModel { values: root.others }

        delegate: Item {
            id: row

            required property DesktopEntry modelData
            required property int index

            readonly property int entryIndex: index + root.maxHits

            width: ListView.view.width
            height: root.rowHeight

            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 2
                anchors.bottomMargin: 2
                visible: root.currentIndex === row.entryIndex
                radius: Theme.insetRadius
                color: Theme.accentDim
                border.width: 1
                border.color: Theme.accent
            }

            AppTile {
                id: tile
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                name: row.modelData.name
                icon: row.modelData.icon
            }

            BodyText {
                anchors.left: tile.right
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                font.pixelSize: 14
                text: row.modelData.name
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onPositionChanged: mouse => root.hover(row.entryIndex, mapToItem(root, mouse.x, mouse.y))
                onClicked: root.activate(row.entryIndex)
            }
        }
    }

    Item {
        id: footer
        x: 1
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 1
        width: parent.width - 2
        height: 41

        Rectangle {
            width: parent.width
            height: 1
            color: Theme.railBorder
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 11
            spacing: 20

            Repeater {
                model: [
                    { keys: "↑ ↓ ← →", action: "move" },
                    { keys: "↵", action: "open" },
                    { keys: "Esc", action: "close" },
                ]

                delegate: Row {
                    id: hint

                    required property var modelData

                    spacing: 4

                    KeyChip { text: hint.modelData.keys }

                    BodyText {
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.muted
                        text: hint.modelData.action
                    }
                }
            }
        }
    }
}
