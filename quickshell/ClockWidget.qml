import QtQuick
import QtQuick.Layouts
import Quickshell

RowLayout {
    spacing: 8

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Text {
        Layout.alignment: Qt.AlignVCenter
        color: "#@text@"
        font.family: "Anthrosevka Mono"
        font.pixelSize: 15
        text: Qt.formatDateTime(clock.date, "hh:mm")
    }

    Text {
        Layout.alignment: Qt.AlignVCenter
        color: "#@muted@"
        font.family: "Anthrosevka Mono"
        font.pixelSize: 12
        text: Qt.formatDateTime(clock.date, "ddd, MMM d")
    }
}
