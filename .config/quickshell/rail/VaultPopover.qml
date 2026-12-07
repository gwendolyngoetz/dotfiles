pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs
import qs.services
import qs.widgets

// The password store: one tab per folder, and a search across all of them. Enter copies the
// selected entry's password, Shift+Enter its username; Up / Down select, Tab switches tabs.
// After a copy it says so and closes by itself, unless it is used again before that.
Popover {
    id: root

    readonly property string defaultEntry: "tools/github"   // selected on open, along with its tab
    readonly property int rowHeight: 40
    readonly property int rowSpacing: 2
    readonly property int maxRows: 8   // longer lists scroll

    property string group: ""
    readonly property bool searching: search.text.trim() !== ""
    readonly property var tabRows: Vault.entries.filter(e => e.group === group)
    readonly property var rows: searching ? Vault.entries.filter(e => matches(e)) : tabRows

    title: "Vault"
    shortcut: "Super V"
    implicitWidth: 340

    function matches(entry) {
        const name = entry.name.toLowerCase();
        return search.text.toLowerCase().split(/\s+/).every(token => name.includes(token));
    }

    function selectDefault() {
        const entry = Vault.entries.find(e => e.name === root.defaultEntry) ?? Vault.entries[0];

        root.group = entry?.group ?? "";
        list.currentIndex = Math.max(0, root.tabRows.indexOf(entry));
    }

    function selectGroup(group) {
        search.text = "";
        root.group = group;
        list.currentIndex = 0;
    }

    function cycleGroup(step) {
        const groups = Vault.groups;
        if (groups.length > 0) root.selectGroup(groups[(groups.indexOf(root.group) + step + groups.length) % groups.length]);
    }

    function copy(index, username) {
        const entry = root.rows[index];
        if (!entry) return;

        if (username) Vault.copyUsername(entry);
        else Vault.copyPassword(entry);
    }

    Component.onCompleted: {
        Vault.dismissFailure();
        Vault.refresh();
        root.selectDefault();
        search.forceActiveFocus();
    }

    // the store changed since the last open, or this is the first one
    Connections {
        target: Vault

        function onEntriesChanged() {
            root.selectDefault();
        }

        function onFinished() {
            closeTimer.restart();
        }
    }

    // long enough to read the notice
    Timer {
        id: closeTimer
        interval: 2000
        onTriggered: Popovers.close()
    }

    Rectangle {
        width: parent.width
        height: 42
        color: Theme.well
        radius: Theme.insetRadius
        border.width: 1
        border.color: Theme.accent

        StrokeIcon {
            x: 13
            anchors.verticalCenter: parent.verticalCenter
            name: "search"
            size: 16
            color: Theme.muted
        }

        TextInput {
            id: search
            anchors.fill: parent
            anchors.leftMargin: 38
            anchors.rightMargin: 12
            focus: true
            clip: true
            color: Theme.text
            selectionColor: Theme.accent
            font.family: Theme.bodyFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter

            onTextChanged: {
                list.currentIndex = 0;
                closeTimer.stop();
            }

            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onTabPressed: root.cycleGroup(1)
            Keys.onBacktabPressed: root.cycleGroup(-1)
            Keys.onReturnPressed: event => root.copy(list.currentIndex, (event.modifiers & Qt.ShiftModifier) !== 0)
            Keys.onEnterPressed: event => root.copy(list.currentIndex, (event.modifiers & Qt.ShiftModifier) !== 0)

            BodyText {
                anchors.fill: parent
                visible: search.text === ""
                color: Theme.placeholder
                text: "Search keys"
            }
        }
    }

    Rectangle {
        id: tabs

        // the width left over by the labels is shared out evenly
        readonly property real tabPadding: (width - 6 - labels.advanceWidth) / Math.max(1, Vault.groups.length)

        visible: Vault.groups.length > 1
        width: parent.width
        height: 36
        color: Theme.well
        radius: Theme.insetRadius

        // the labels run together: their advance is the sum of the advances
        TextMetrics {
            id: labels
            font.family: Theme.bodyFont
            font.pixelSize: 13
            font.weight: Font.Medium
            text: Vault.groups.join("")
        }

        Row {
            x: 3
            y: 3

            Repeater {
                model: ScriptModel { values: Vault.groups }

                delegate: Rectangle {
                    id: tab

                    required property string modelData

                    readonly property bool current: !root.searching && root.group === modelData

                    width: tabMetrics.advanceWidth + tabs.tabPadding
                    height: tabs.height - 6
                    radius: 8
                    color: current ? Theme.selected : "transparent"

                    TextMetrics {
                        id: tabMetrics
                        font: labels.font
                        text: tab.modelData
                    }

                    BodyText {
                        anchors.centerIn: parent
                        color: tab.current || tabArea.containsMouse ? Theme.text : Theme.muted
                        font.weight: tab.current ? Font.DemiBold : Font.Normal
                        text: tab.modelData
                    }

                    MouseArea {
                        id: tabArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.selectGroup(tab.modelData)
                    }
                }
            }
        }
    }

    // as tall as the selected tab needs; searching does not resize it
    ListView {
        id: list

        readonly property int shownRows: Math.max(1, Math.min(root.maxRows, root.tabRows.length))

        width: parent.width
        height: shownRows * (root.rowHeight + root.rowSpacing) - root.rowSpacing
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: 0
        spacing: root.rowSpacing
        model: ScriptModel { values: root.rows }
        onCurrentIndexChanged: closeTimer.stop()

        delegate: Rectangle {
            id: row

            required property var modelData
            required property int index

            readonly property bool current: ListView.isCurrentItem

            width: ListView.view.width
            height: root.rowHeight
            radius: Theme.insetRadius
            color: current ? Theme.selected : "transparent"

            StrokeIcon {
                id: icon
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                name: "key"
                size: 16
                color: row.current ? Theme.accentText : Theme.muted
            }

            BodyText {
                anchors.left: icon.right
                anchors.leftMargin: 8
                anchors.right: hint.visible ? hint.left : parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                font.weight: row.current ? Font.DemiBold : Font.Normal
                text: root.searching ? row.modelData.name : row.modelData.label
            }

            BodyText {
                id: hint
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                visible: row.current
                color: Theme.muted
                font.pixelSize: 11
                font.weight: Font.Medium
                text: "↵ pass · ⇧↵ user"
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                // only real pointer movement selects, not rows scrolling past a resting pointer
                onPositionChanged: list.currentIndex = row.index
                onClicked: mouse => root.copy(row.index, (mouse.modifiers & Qt.ShiftModifier) !== 0)
            }
        }

        BodyText {
            visible: list.count === 0
            height: root.rowHeight
            width: parent.width
            leftPadding: 10
            elide: Text.ElideRight
            color: Theme.muted
            text: root.searching ? "No matching keys" : "No entries in " + Vault.store
        }
    }

    Rectangle {
        visible: Vault.message !== ""
        width: parent.width
        height: 37
        radius: Theme.insetRadius
        color: Vault.failed ? Theme.danger : Theme.notice
        border.width: 1
        border.color: Vault.failed ? Qt.lighter(Theme.danger, 1.4) : Theme.noticeBorder

        BodyText {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 2 * x - (clears.visible ? clears.width + 8 : 0)
            elide: Text.ElideRight
            color: Vault.failed ? Theme.dangerText : Theme.text
            font.pixelSize: 12
            text: Vault.message
        }

        BodyText {
            id: clears
            visible: !Vault.failed
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.accentLight
            font.pixelSize: 12
            text: `clears in ${Vault.clearsIn}s`
        }
    }
}
