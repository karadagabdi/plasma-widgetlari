import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import "ceviri.js" as C

KCM.SimpleKCM {
    property alias cfg_habitDir: klasor.text
    property alias cfg_color: renk.text
    property alias cfg_obsidianTable: tablo.text
    property alias cfg_dayCount: gun.value
    property string cfg_startDate

    Kirigami.FormLayout {
        RowLayout {
            Kirigami.FormData.label: C.t("folder")
            QQC2.TextField {
                id: klasor
                Layout.minimumWidth: Kirigami.Units.gridUnit * 18
                placeholderText: "~/.local/share/plasma-habit-tracker"
            }
            QQC2.Button {
                icon.name: "folder-open"
                onClicked: klasorSec.open()
            }
            QQC2.Button {
                icon.name: "edit-clear"
                enabled: klasor.text !== ""
                onClicked: klasor.text = ""
                QQC2.ToolTip.text: C.t("useDefault"); QQC2.ToolTip.visible: hovered
            }
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 26
            text: C.t("folderHint")
            wrapMode: Text.WordWrap
            opacity: 0.7
        }

        RowLayout {
            Kirigami.FormData.label: C.t("table")
            QQC2.TextField {
                id: tablo
                Layout.minimumWidth: Kirigami.Units.gridUnit * 18
                placeholderText: "…/Obsidian/Takvim.canvas"
            }
            QQC2.Button {
                icon.name: "document-open"
                onClicked: tabloSec.open()
            }
            QQC2.Button {
                icon.name: "edit-clear"
                enabled: tablo.text !== ""
                onClicked: tablo.text = ""
                QQC2.ToolTip.text: C.t("noTable"); QQC2.ToolTip.visible: hovered
            }
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 26
            text: C.t("tableHint")
            wrapMode: Text.WordWrap
            opacity: 0.7
        }

        RowLayout {
            Kirigami.FormData.label: C.t("color")
            QQC2.TextField { id: renk; Layout.preferredWidth: Kirigami.Units.gridUnit * 7 }
            Rectangle {
                width: Kirigami.Units.gridUnit * 1.5; height: width; radius: 4
                color: renk.text
                border.color: Kirigami.Theme.disabledTextColor
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: renkSec.open() }
            }
        }

        QQC2.SpinBox {
            id: gun
            Kirigami.FormData.label: C.t("days")
            from: 1; to: 31
        }
    }

    FolderDialog {
        id: klasorSec
        onAccepted: klasor.text = decodeURIComponent(selectedFolder.toString().replace(/^file:\/\//, ""))
    }
    FileDialog {
        id: tabloSec
        nameFilters: ["Obsidian (*.md *.canvas)"]
        onAccepted: tablo.text = decodeURIComponent(selectedFile.toString().replace(/^file:\/\//, ""))
    }
    ColorDialog {
        id: renkSec
        selectedColor: renk.text
        onAccepted: renk.text = selectedColor.toString()
    }
}
