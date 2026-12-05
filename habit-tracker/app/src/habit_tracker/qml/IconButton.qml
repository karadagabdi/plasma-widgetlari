import QtQuick
import QtQuick.Controls.Basic as C

Item {
    id: b
    property string icon
    property string tip
    property bool danger: false
    signal clicked()
    width: 26; height: 26

    Rectangle {
        anchors.fill: parent; anchors.margins: 2; radius: 4
        color: b.danger ? "#e05555" : "#ffffff"
        opacity: b.danger ? 0.9 : (area.containsMouse ? 0.15 : 0)
    }
    Image {
        anchors.centerIn: parent
        width: 16; height: 16
        sourceSize: Qt.size(32, 32)
        source: iconDir + b.icon + ".svg"
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: b.clicked()
    }
    C.ToolTip { text: b.tip; visible: area.containsMouse && b.tip !== ""; delay: 600 }
}
