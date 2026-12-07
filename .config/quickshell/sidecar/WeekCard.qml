pragma ComponentBehavior: Bound
import QtQuick
import qs
import qs.services
import qs.widgets

// Sunday to Saturday of the current week
Card {
    id: root

    title: "This week"

    Row {
        id: days
        width: parent.width

        Repeater {
            model: 7

            delegate: Item {
                id: day

                required property int index

                readonly property bool today: index === Time.now.getDay()
                readonly property date date: new Date(Time.now.getFullYear(), Time.now.getMonth(),
                    Time.now.getDate() - Time.now.getDay() + index)

                width: days.width / 7
                height: 52

                SmallLabel {
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: 14
                    text: "SMTWTFS"[day.index]
                }

                Rectangle {
                    y: 20
                    width: parent.width
                    height: 32
                    radius: 8
                    color: day.today ? Theme.accent : "transparent"

                    NumberText {
                        anchors.centerIn: parent
                        color: day.today ? "#FFFFFF" : Theme.text
                        weight: day.today ? Font.DemiBold : Font.Medium
                        text: day.date.getDate()
                    }
                }
            }
        }
    }
}
