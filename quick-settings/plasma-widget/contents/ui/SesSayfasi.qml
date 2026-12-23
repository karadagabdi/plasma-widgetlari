/*
 * Ses çıkışı sayfası: varsayılan çıkışı seç (Windows 11'deki "Ses çıkışı").
 * Sound output page: pick the default output (Windows 11 "Sound output").
 * cikisModeli rolleri / roles: Description, Default, PulseObject (plasma-pa ile aynı / same as plasma-pa)
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import "ceviri.js" as C
import "yardimci.js" as Y

Item {
    id: sayfa
    required property QtObject arka
    property real enAz: 0
    signal geri()

    readonly property real istenenYukseklik: Math.max(enAz, Math.min(baslik.implicitHeight + (liste.count > 0 ? Math.max(liste.count * 50 - 2, liste.contentHeight) : 100) + 8 + altBag.implicitHeight + 12, 480))

    SayfaBasligi {
        id: baslik
        width: parent.width
        baslik: C.t("sesCikisi")
        onGeri: sayfa.geri()
    }

    ListView {
        id: liste
        anchors { top: baslik.bottom; left: parent.left; right: parent.right; bottom: altBag.top }
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        anchors.bottomMargin: 8
        clip: true
        spacing: 2
        boundsBehavior: Flickable.StopAtBounds
        model: sayfa.arka.cikisModeli
        T.ScrollBar.vertical: KaydirmaCubugu {}
        delegate: Rectangle {
            id: satir
            // Roller büyük harfle başlar, required olamaz: model üzerinden okunur
            // The roles start with a capital, so they can't be required properties: read via model
            required property var model
            readonly property string aciklama: model.Description
            readonly property bool varsayilan: model.Default
            readonly property color metin: Kirigami.Theme.textColor
            width: ListView.view.width
            height: 48
            radius: 6
            color: fare.pressed ? Y.saydam(metin, 0.03) : fare.containsMouse ? Y.saydam(metin, 0.05) : "transparent"
            Behavior on color { ColorAnimation { duration: 70 } }

            Rectangle {
                visible: satir.varsayilan
                x: 0; y: (parent.height - height) / 2
                width: 3; height: 18; radius: 1.5
                color: Kirigami.Theme.highlightColor
            }
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 14
                Kirigami.Icon {
                    implicitWidth: 24; implicitHeight: 24
                    source: /blue|head|kulak|kopf/i.test(satir.aciklama) ? "audio-headphones-symbolic" : "audio-speakers-symbolic"
                    isMask: true
                    color: satir.metin
                }
                Text {
                    text: satir.aciklama
                    color: satir.metin
                    font.weight: satir.varsayilan ? Font.DemiBold : Font.Normal
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Kirigami.Icon {
                    visible: satir.varsayilan
                    implicitWidth: 16; implicitHeight: 16
                    source: "checkmark-symbolic"
                    fallback: "dialog-ok-apply-symbolic"
                    isMask: true
                    color: Kirigami.Theme.highlightColor
                }
            }
            MouseArea {
                id: fare
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: sayfa.arka.cikisSec(satir.model.PulseObject)
            }
        }
    }

    Text {
        anchors.centerIn: liste
        visible: liste.count === 0
        text: C.t("cikisYok")
        color: Y.saydam(Kirigami.Theme.textColor, 0.7)
    }

    Dugme {
        id: altBag
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 12
        anchors.bottomMargin: 10
        tur: "duz"
        text: C.t("digerSes")
        onClicked: sayfa.arka.ac("ses-ayar")
    }
}
