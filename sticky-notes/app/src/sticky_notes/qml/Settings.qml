import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Dialogs

ApplicationWindow {
    id: s
    title: tr.settings + " — " + tr.appName
    width: 520
    height: 300
    visible: false

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 10

        Label { text: tr.notesDir; font.bold: true }
        RowLayout {
            Layout.fillWidth: true
            TextField { Layout.fillWidth: true; readOnly: true; text: notes.effectiveNotesDir }
            Button { text: tr.choose; onClicked: { folderDialog.currentFolder = ui.notesFolderUrl(); folderDialog.open(); } }
            Button { text: tr.useDefault; enabled: notes.notesDir !== ""; onClicked: notes.notesDir = "" }
        }
        Label { text: tr.notesHint; wrapMode: Text.Wrap; Layout.fillWidth: true; opacity: 0.7 }
        CheckBox { text: tr.startAtLogin; checked: notes.autostart; onToggled: notes.autostart = checked }
        Item { Layout.fillHeight: true }
        RowLayout {
            Layout.fillWidth: true
            Label { text: tr.version + " " + appVersion; opacity: 0.6 }
            Item { Layout.fillWidth: true }
            Button { text: tr.quit; onClicked: Qt.quit() }
        }
    }

    FolderDialog {
        id: folderDialog
        onAccepted: notes.notesDir = ui.localPath(selectedFolder)
    }
}
