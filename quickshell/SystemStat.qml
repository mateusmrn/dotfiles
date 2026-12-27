import QtQuick
import QtQuick.Layouts

ColumnLayout {
    property string label: ""
    property string value: ""
    property real percent: 0
    property string device: ""

    spacing: 5

    RowLayout {
        Layout.fillWidth: true

        Text {
            Layout.fillWidth: true
            font.family: "Anthrosevka Mono"
            font.pixelSize: 12
            color: "#@text@"
            text: label
        }

        Text {
            font.family: "Anthrosevka Mono"
            font.pixelSize: 12
            color: "#@muted@"
            text: value
        }
    }

    Text {
        visible: device.length > 0
        font.pixelSize: 10
        color: "#@muted@"
        opacity: 0.75
        text: device
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 5
        radius: 999
        color: "#@raised@"

        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            radius: parent.radius
            width: parent.width * Math.min(1, Math.max(0, percent / 100))
            color: "#@accent@"
        }
    }
}
