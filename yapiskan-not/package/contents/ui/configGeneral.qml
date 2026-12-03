import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import "ceviri.js" as C

KCM.SimpleKCM {
    property alias cfg_notesDir: klasor.text
    property string cfg_noteFile
    property string cfg_text
    property string cfg_color
    property int cfg_fontSize

    Kirigami.FormLayout {
        RowLayout {
            Kirigami.FormData.label: C.t("notesDir")
            QQC2.TextField {
                id: klasor
                Layout.minimumWidth: Kirigami.Units.gridUnit * 18
                placeholderText: "…/Obsidian/Notlar"
            }
            QQC2.Button {
                icon.name: "folder-open"
                onClicked: klasorSec.open()
            }
            QQC2.Button {
                icon.name: "edit-clear"
                enabled: klasor.text !== ""
                onClicked: klasor.text = ""
                QQC2.ToolTip.text: C.t("noFolder"); QQC2.ToolTip.visible: hovered
            }
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 26
            text: C.t("notesHint")
            wrapMode: Text.WordWrap
            opacity: 0.7
        }
        QQC2.Label {
            Kirigami.FormData.label: C.t("linkedFile")
            visible: cfg_noteFile !== "" && klasor.text !== ""
            text: cfg_noteFile
            font.italic: true
        }
    }

    FolderDialog {
        id: klasorSec
        onAccepted: klasor.text = decodeURIComponent(selectedFolder.toString().replace(/^file:\/\//, ""))
    }
}
