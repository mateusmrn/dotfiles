import QtQuick
import Quickshell.Hyprland

Row {
    id: root
    spacing: 4

    function sortedWorkspaces() {
        const list = Hyprland.workspaces.values.slice();
        list.sort((a, b) => a.id - b.id);
        return list;
    }

    Repeater {
        model: root.sortedWorkspaces()

        Rectangle {
            required property var modelData

            width: 22
            height: 22
            radius: 7
            color: modelData.active ? "#e5344a" : "transparent"

            Text {
                anchors.centerIn: parent
                text: modelData.id
                font.pixelSize: 12
                font.family: "Anthrosevka Mono"
                color: modelData.active ? "#1a0508" : "#a9878a"
            }

            TapHandler {
                onTapped: modelData.activate()
            }
        }
    }
}
