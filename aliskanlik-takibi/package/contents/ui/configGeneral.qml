import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_habitDir: klasor.text
    property alias cfg_color: renk.text
    property alias cfg_dayCount: gun.value
    property string cfg_startDate

    Kirigami.FormLayout {
        RowLayout {
            Kirigami.FormData.label: "Alışkanlık klasörü:"
            QQC2.TextField {
                id: klasor
                Layout.minimumWidth: Kirigami.Units.gridUnit * 18
                placeholderText: "/home/kullanici/Obsidian/Alışkanlıklar"
            }
            QQC2.Button {
                icon.name: "folder-open"
                onClicked: klasorSec.open()
            }
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            text: "Habit Tracker 21 eklentisinin okuduğu klasör. Her alışkanlık bu klasörde bir .md notudur."
            wrapMode: Text.WordWrap
            opacity: 0.7
        }

        RowLayout {
            Kirigami.FormData.label: "İşaret rengi:"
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
            Kirigami.FormData.label: "Gösterilen gün sayısı:"
            from: 1; to: 31
        }
    }

    FolderDialog {
        id: klasorSec
        onAccepted: klasor.text = decodeURIComponent(selectedFolder.toString().replace(/^file:\/\//, ""))
    }
    ColorDialog {
        id: renkSec
        selectedColor: renk.text
        onAccepted: renk.text = selectedColor.toString()
    }
}
