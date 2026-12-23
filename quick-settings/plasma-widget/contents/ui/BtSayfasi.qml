/*
 * Bluetooth sayfası: anahtar, eşleştirilmiş cihazlar, cihaz ekleme ve ayarlar.
 * Bluetooth page: switch, paired devices, add device and settings.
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
    property int seciliIndis: -1
    readonly property int cihazSayisi: arka.btAcik ? arka.btCihazlar.length : 0   // satır 56 + aralık 2 / row 56 + gap 2

    readonly property real istenenYukseklik: Math.max(enAz, Math.min(baslik.implicitHeight + (cihazSayisi > 0 ? Math.max(cihazSayisi * 58 - 2, liste.contentHeight) : 120) + 8 + altSira.implicitHeight + 12, 520))

    SayfaBasligi {
        id: baslik
        width: parent.width
        baslik: C.t("bluetooth")
        onGeri: sayfa.geri()
        Anahtar {
            checked: sayfa.arka.btAcik
            onToggled: sayfa.arka.btAc(checked)
            Accessible.name: C.t("bluetooth")
        }
    }

    ListView {
        id: liste
        anchors { top: baslik.bottom; left: parent.left; right: parent.right; bottom: altSira.top }
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        anchors.bottomMargin: 8
        clip: true
        spacing: 2
        boundsBehavior: Flickable.StopAtBounds
        model: sayfa.arka.btAcik ? sayfa.arka.btCihazlar : []
        T.ScrollBar.vertical: KaydirmaCubugu {}
        delegate: BtSatiri {
            id: satir
            required property var modelData
            required property int index
            cihaz: modelData
            secili: sayfa.seciliIndis === index
            onSec: sayfa.seciliIndis = secili ? -1 : index
            onDegistir: {
                sayfa.arka.btDegistir(modelData, hata => {
                    satir.bekliyor = false;
                    satir.hata = hata;
                });
            }
        }
    }

    Column {
        anchors.centerIn: liste
        spacing: 10
        visible: liste.count === 0
        Kirigami.Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 32; height: 32
            source: sayfa.arka.btAcik ? "bluetooth-symbolic" : "bluetooth-disabled-symbolic"
            fallback: "bluetooth-symbolic"
            isMask: true
            color: Y.saydam(Kirigami.Theme.textColor, 0.6)
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: sayfa.arka.btAcik ? C.t("btYok") : C.t("btKapali")
            color: Y.saydam(Kirigami.Theme.textColor, 0.7)
        }
    }

    RowLayout {
        id: altSira
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        anchors.bottomMargin: 10
        Dugme {
            tur: "duz"
            text: C.t("digerBt")
            onClicked: sayfa.arka.ac("bt-ayar")
        }
        Item { Layout.fillWidth: true }
        Dugme {
            visible: sayfa.arka.btAcik
            tur: "duz"
            simge: "list-add-symbolic"
            ipucu: C.t("cihazEkle")
            onClicked: sayfa.arka.ac("bt-ekle")
            Accessible.name: C.t("cihazEkle")
        }
    }
}
