import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Dialogs

ApplicationWindow {
    id: s
    title: tr.settings + " — " + tr.appName
    width: 560
    height: 440
    visible: false

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 8

        Label { text: tr.folder; font.bold: true }
        RowLayout {
            Layout.fillWidth: true
            TextField { Layout.fillWidth: true; readOnly: true; text: board.effectiveHabitDir }
            Button { text: tr.choose; onClicked: { folderDialog.currentFolder = ui.folderUrl(board.effectiveHabitDir); folderDialog.open(); } }
            Button { text: tr.useDefault; enabled: board.habitDir !== ""; onClicked: board.habitDir = "" }
        }
        Label { text: tr.folderHint; wrapMode: Text.Wrap; Layout.fillWidth: true; opacity: 0.7 }

        Label { text: tr.table; font.bold: true }
        RowLayout {
            Layout.fillWidth: true
            TextField { Layout.fillWidth: true; readOnly: true; text: board.obsidianTable }
            Button { text: tr.choose; onClicked: tableDialog.open() }
            Button { text: tr.noTable; enabled: board.obsidianTable !== ""; onClicked: board.obsidianTable = "" }
        }
        Label { text: tr.tableHint; wrapMode: Text.Wrap; Layout.fillWidth: true; opacity: 0.7 }

        RowLayout {
            Label { text: tr.color }
            Rectangle {
                width: 28; height: 20; radius: 4; color: board.color; border.color: "#55000000"
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: colorDialog.open() }
            }
            Item { width: 20 }
            Label { text: tr.days }
            SpinBox { from: 1; to: 31; value: board.dayCount; onValueModified: board.dayCount = value }
        }
        CheckBox { text: tr.startAtLogin; checked: board.autostart; onToggled: board.autostart = checked }
        Item { Layout.fillHeight: true }
        RowLayout {
            Layout.fillWidth: true
            Label { text: tr.version + " " + appVersion; opacity: 0.6 }
            Item { Layout.fillWidth: true }
            Button { text: tr.quit; onClicked: Qt.quit() }
        }
    }

    FolderDialog { id: folderDialog; onAccepted: board.habitDir = ui.localPath(selectedFolder) }
    FileDialog {
        id: tableDialog
        nameFilters: ["Obsidian (*.md *.canvas)"]
        onAccepted: board.obsidianTable = ui.localPath(selectedFile)
    }
    ColorDialog { id: colorDialog; selectedColor: board.color; onAccepted: board.color = selectedColor.toString() }
}
