import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth

PopupWindow {
    id: root

    property var panelWindow
    property var anchorItem

    color: "transparent"
    implicitWidth: 236
    implicitHeight: column.implicitHeight + 24

    anchor {
        window: panelWindow
        item: anchorItem
        rect {
            x: anchorItem ? anchorItem.width - root.implicitWidth + 10 : 0
            y: anchorItem ? anchorItem.height + 15 : 0
            w: 1
            h: 1
        }
        edges: Edges.Top | Edges.Left
        gravity: Edges.Bottom | Edges.Right
    }

    Rectangle {
        anchors.fill: parent
        radius: 15
        color: "#e0@surface@"
        border.width: 1
        border.color: "#29@accentSoft@"

        ColumnLayout {
            id: column
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 12
            spacing: 10

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    font.family: "Anthrosevka Mono"
                    font.pixelSize: 13
                    font.bold: true
                    color: "#@text@"
                    text: "Bluetooth"
                }

                Rectangle {
                    id: toggle
                    width: 34
                    height: 20
                    radius: 999
                    color: (Bluetooth.defaultAdapter && Bluetooth.defaultAdapter.enabled)
                        ? "#59@accent@"
                        : "#@raised@"

                    Rectangle {
                        width: 16
                        height: 16
                        radius: 8
                        y: 2
                        x: (Bluetooth.defaultAdapter && Bluetooth.defaultAdapter.enabled) ? 16 : 2
                        color: (Bluetooth.defaultAdapter && Bluetooth.defaultAdapter.enabled) ? "#@accent@" : "#@muted@"

                        Behavior on x {
                            NumberAnimation { duration: 120 }
                        }
                    }

                    TapHandler {
                        onTapped: {
                            if (Bluetooth.defaultAdapter)
                                Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled;
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: "#29@accentSoft@"
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                opacity: (Bluetooth.defaultAdapter && Bluetooth.defaultAdapter.enabled) ? 1.0 : 0.4
                enabled: (Bluetooth.defaultAdapter && Bluetooth.defaultAdapter.enabled)

                Behavior on opacity {
                    NumberAnimation { duration: 120 }
                }

                Text {
                    Layout.fillWidth: true
                    visible: pairedRepeater.count === 0
                    font.family: "Anthrosevka Mono"
                    font.pixelSize: 12
                    color: "#@muted@"
                    text: "No paired devices"
                }

                Repeater {
                    id: pairedRepeater
                    model: Bluetooth.defaultAdapter
                        ? [...Bluetooth.defaultAdapter.devices.values].filter(d => d.paired)
                        : []

                    Rectangle {
                        required property var modelData

                        Layout.fillWidth: true
                        implicitHeight: label.implicitHeight + 10
                        radius: 7
                        color: itemHover.hovered ? "#@raised@" : "transparent"

                        RowLayout {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 8

                            Text {
                                id: label
                                Layout.fillWidth: true
                                font.family: "Anthrosevka Mono"
                                font.pixelSize: 12
                                elide: Text.ElideRight
                                color: modelData.connected ? "#@accent@" : "#@text@"
                                text: modelData.name || modelData.deviceName
                            }

                            Text {
                                Layout.alignment: Qt.AlignVCenter
                                visible: modelData.connected && modelData.batteryAvailable
                                font.family: "Anthrosevka Mono"
                                font.pixelSize: 11
                                color: "#@muted@"
                                text: Math.round(modelData.battery * 100) + "%"
                            }

                            Text {
                                Layout.alignment: Qt.AlignVCenter
                                visible: modelData.connected
                                font.pixelSize: 15
                                color: "#@accent@"
                                text: "✓"
                            }
                        }

                        HoverHandler {
                            id: itemHover
                        }

                        TapHandler {
                            onTapped: modelData.connected ? modelData.disconnect() : modelData.connect()
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: "#29@accentSoft@"
            }

            Rectangle {
                id: manageDevicesButton
                Layout.fillWidth: true
                implicitHeight: manageDevicesLabel.implicitHeight + 10
                radius: 7
                color: manageDevicesHover.hovered ? "#@raised@" : "transparent"

                Text {
                    id: manageDevicesLabel
                    anchors.centerIn: parent
                    font.family: "Anthrosevka Mono"
                    font.pixelSize: 12
                    color: "#@accent@"
                    text: "Manage devices"
                }

                HoverHandler {
                    id: manageDevicesHover
                }

                TapHandler {
                    onTapped: manageDevicesProc.running = true
                }
            }
        }
    }

    Process {
        id: manageDevicesProc
        command: ["kcmshell6", "kcm_bluetooth"]
    }
}
