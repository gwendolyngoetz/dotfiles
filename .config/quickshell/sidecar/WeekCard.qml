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
        spacing: 6

        Repeater {
            model: 7

            delegate: Rectangle {
                id: day

                required property int index

                readonly property bool today: index === Time.now.getDay()
                readonly property date date: new Date(Time.now.getFullYear(), Time.now.getMonth(),
                    Time.now.getDate() - Time.now.getDay() + index)

                width: (days.width - 6 * days.spacing) / 7
                height: 70
                radius: Theme.insetRadius
                color: today ? Theme.accent : Theme.inset

                SmallLabel {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.top
                    anchors.verticalCenterOffset: 17
                    color: day.today ? "#E1DEFC" : Theme.label
                    text: Qt.formatDate(day.date, "ddd")
                }

                NumberText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.top
                    anchors.verticalCenterOffset: 44
                    color: day.today ? "#FFFFFF" : Theme.text
                    font.pixelSize: 22
                    weight: day.today ? Font.DemiBold : Font.Medium
                    text: day.date.getDate()
                }
            }
        }
    }
}
