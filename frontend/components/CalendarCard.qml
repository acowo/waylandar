import QtQuick
import ".."

Rectangle {
    property var eventData: null
    property bool isExpanded: false
    property string timeFormat: "24h"

    signal toggleExpand()

    readonly property int horizontalPadding: 16
    readonly property int topRowHeight: 72

    function eventStart() {
        if (!eventData || !eventData.start)
            return new Date()

        let d = new Date(eventData.start)

        if (eventData.start.length === 10) {
            let p = eventData.start.split("-")
            d = new Date(Number(p[0]), Number(p[1]) - 1, Number(p[2]))
        }

        return d
    }

    function eventEnd() {
        if (!eventData || !eventData.end)
            return eventStart()

        let d = new Date(eventData.end)

        if (eventData.end.length === 10) {
            let p = eventData.end.split("-")
            d = new Date(Number(p[0]), Number(p[1]) - 1, Number(p[2]))
        }

        return d
    }

    function formatTime(date) {
        return date.toLocaleTimeString(
            Qt.locale(),
            timeFormat === "24h" ? "HH:mm" : "h:mm AP"
        )
    }

    function formatDate(date) {
        return date.toLocaleDateString(Qt.locale(), "ddd d MMM")
    }

    readonly property bool allDay:
        eventData && eventData.start
            ? eventData.start.length === 10
            : false

    readonly property string timeRange: {
        if (!eventData || !eventData.start)
            return ""

        if (allDay)
            return "ALL DAY"

        let start = eventStart()
        let end = eventEnd()

        let result = formatTime(start)

        if (eventData.end && eventData.end !== eventData.start)
            result += "–" + formatTime(end)

        return result
    }

    readonly property bool ongoing: {
        if (!eventData || !eventData.start || allDay)
            return false

        let now = new Date()
        return eventStart() <= now && now <= eventEnd()
    }

    height: topRowHeight + (isExpanded ? expandedDetails.height + 20 : 0)

    radius: 12
    color: cardMouseArea.containsMouse
        ? Theme.surfaceVariant
        : Theme.surface

    clip: true

    Behavior on height {
        NumberAnimation {
            duration: 220
            easing.type: Easing.OutQuart
        }
    }

    Behavior on color {
        ColorAnimation { duration: 140 }
    }

    MouseArea {
        id: cardMouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: toggleExpand()
    }

    // Main event row
    Item {
        id: topRow
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: topRowHeight

        Rectangle {
            id: accentBar

            width: 3
            height: 42
            radius: 2

            anchors.left: parent.left
            anchors.leftMargin: horizontalPadding
            anchors.verticalCenter: parent.verticalCenter

            color: eventData && eventData.calendar_color
                ? eventData.calendar_color
                : Theme.primary
        }

        Column {
            anchors.left: accentBar.right
            anchors.leftMargin: 12
            anchors.right: timeColumn.left
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter

            spacing: 5

            Text {
                width: parent.width

                text: eventData ? eventData.title : ""
                font.family: Fonts.headerFamily
                font.pixelSize: Fonts.px(14)
                font.weight: Font.DemiBold

                color: Theme.colorOnBackground

                elide: Text.ElideRight
            }

            Text {
                width: parent.width

                text: {
                    if (!eventData)
                        return ""

                    let parts = []

                    if (eventData.calendar_name)
                        parts.push(eventData.calendar_name)

                    if (eventData.location)
                        parts.push(eventData.location)

                    return parts.join(" · ")
                }

                font.family: Fonts.family
                font.pixelSize: Fonts.px(11)

                color: Theme.colorOnSurfaceVariant
                elide: Text.ElideRight
            }

            Text {
                visible: ongoing

                text: "IN PROGRESS"
                font.family: Fonts.family
                font.pixelSize: Fonts.px(9)
                font.weight: Font.Bold
                color: Theme.tertiary
            }
        }

        Column {
            id: timeColumn

            anchors.right: parent.right
            anchors.rightMargin: horizontalPadding
            anchors.verticalCenter: parent.verticalCenter

            spacing: 4

            Text {
                text: timeRange

                font.family: Fonts.timeFamily
                font.pixelSize: Fonts.px(12)
                font.weight: Font.Medium

                color: Theme.primary
                horizontalAlignment: Text.AlignRight
            }

            Text {
                text: eventData && eventData.start
                    ? formatDate(eventStart())
                    : ""

                font.family: Fonts.family
                font.pixelSize: Fonts.px(10)

                color: Theme.colorOnSurfaceVariant
                horizontalAlignment: Text.AlignRight
            }
        }
    }

    // Expanded event details
    Item {
        id: expandedDetails

        anchors.top: topRow.bottom
        anchors.left: parent.left
        anchors.right: parent.right

        anchors.leftMargin: 31
        anchors.rightMargin: horizontalPadding

        height: isExpanded ? detailColumn.implicitHeight + 20 : 0
        opacity: isExpanded ? 1 : 0
        visible: isExpanded

        Column {
            id: detailColumn

            width: parent.width
            spacing: 12

            Text {
                width: parent.width

                text: {
                    if (!eventData || !eventData.reminders
                        || eventData.reminders.length === 0)
                        return "No reminder set"

                    let reminders = eventData.reminders.map(
                        r => r === 0
                            ? "At time of event"
                            : r + " min before"
                    )

                    return "Reminder · " + reminders.join(", ")
                }

                font.family: Fonts.family
                font.pixelSize: Fonts.px(11)
                font.weight: Font.Medium

                color: Theme.tertiary
                wrapMode: Text.WordWrap
            }

            Text {
                width: parent.width

                text: eventData && eventData.description
                    ? eventData.description
                    : "No additional description."

                font.family: Fonts.family
                font.pixelSize: Fonts.px(12)

                color: Theme.colorOnSurfaceVariant
                wrapMode: Text.WordWrap
            }

            Rectangle {
                width: 132
                height: 30
                radius: 7

                color: Theme.primary

                Row {
                    anchors.centerIn: parent
                    spacing: 7

                    Text {
                        text: "Open in browser"
                        font.family: Fonts.family
                        font.pixelSize: Fonts.px(11)
                        font.weight: Font.DemiBold
                        color: Theme.colorOnPrimary
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                onClicked: {
   		    let url = eventData?.link || ""
    		    if (!url && eventData?.description) {
        		let match = eventData.description.match(/https?:\/\/[^\s]+/)
        	    if (match)
            		url = match[0]
    		    }
    	    	    if (url)
        	        Qt.openUrlExternally(url)
		}
	      }
            }
        }
    }
}
