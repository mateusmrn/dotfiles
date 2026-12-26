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
        color: "#f0e4e0"
        font.family: "Anthrosevka Mono"
        font.pixelSize: 15
        text: Qt.formatDateTime(clock.date, "hh:mm")
    }

    Text {
        Layout.alignment: Qt.AlignVCenter
        color: "#a9878a"
        font.family: "Anthrosevka Mono"
        font.pixelSize: 12
        text: Qt.formatDateTime(clock.date, "ddd, MMM d")
    }
}
