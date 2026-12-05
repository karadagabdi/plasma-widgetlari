import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

ApplicationWindow {
    id: n
    title: tr.gnomeTitle
    width: 420
    height: 170
    visible: true

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        Label { text: tr.gnomeTitle; font.bold: true }
        Label { text: tr.gnomeBody; wrapMode: Text.Wrap; Layout.fillWidth: true }
        Item { Layout.fillHeight: true }
        Button {
            Layout.alignment: Qt.AlignRight
            text: tr.ok
            onClicked: { notes.gnomeNoticeShown = true; n.close(); }
        }
    }
}
