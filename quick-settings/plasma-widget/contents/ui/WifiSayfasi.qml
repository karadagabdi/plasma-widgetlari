/*
 * Wi-Fi sayfası (Windows 11): başlıkta anahtar, sinyal çubuklu ağ listesi, altta ayarlar bağlantısı.
 * Açıkken birkaç saniyede bir tarar. Satırlar taşınırken kayarak yer değiştirir.
 * Wi-Fi page (Windows 11): a switch in the header, networks with signal bars, a settings link below.
 * Scans every few seconds while open. Rows slide when they move.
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
    property string seciliSsid: ""

    // Satır sayısından hesaplanır: ilk karede satırlar henüz yokken contentHeight 0 olur ve pencere önce
    // kısa sonra uzun boyutlanıp titrer. Açık satır varsa gerçek içerik yüksekliği kullanılır.
    // Computed from the row count: on the first frame the rows don't exist yet, contentHeight is 0 and the
    // window would resize short then tall. An expanded row makes contentHeight the larger one.
    readonly property int agSayisi: arka.wifiAcik ? arka.agModeli.count : 0
    readonly property real listeYuksekligi: agSayisi > 0 ? Math.max(agSayisi * 58 - 2, liste.contentHeight) : 120
    readonly property real istenenYukseklik: Math.max(enAz, Math.min(baslik.implicitHeight + listeYuksekligi + 8 + altBag.implicitHeight + 12, 540))

    Component.onCompleted: arka.wifiSayfasi(true)
    Component.onDestruction: arka.wifiSayfasi(false)

    Connections {
        target: sayfa.arka
        function onBaglandi(ssid) { if (sayfa.seciliSsid === ssid) sayfa.seciliSsid = ""; }
    }

    SayfaBasligi {
        id: baslik
        width: parent.width
        baslik: C.t("wifi")
        onGeri: sayfa.geri()
        Item {
            implicitWidth: 32; implicitHeight: 32
            visible: sayfa.arka.wifiAcik
            Yukleniyor {
                anchors.centerIn: parent
                width: 16; height: 16
                visible: sayfa.arka.taraniyor
            }
            Dugme {
                anchors.fill: parent
                visible: !sayfa.arka.taraniyor
                tur: "duz"
                simge: "view-refresh-symbolic"
                ipucu: C.t("yenile")
                onClicked: sayfa.arka.tara()
            }
        }
        Anahtar {
            checked: sayfa.arka.wifiAcik
            onToggled: sayfa.arka.wifiAc(checked)
            Accessible.name: C.t("wifi")
        }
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
        model: sayfa.arka.wifiAcik ? sayfa.arka.agModeli : null
        T.ScrollBar.vertical: KaydirmaCubugu {}
        delegate: AgSatiri {
            secili: sayfa.seciliSsid === ssid
            baglaniyor: sayfa.arka.baglanilan === ssid
            hata: sayfa.arka.hataSsid === ssid ? sayfa.arka.hata : ""
            onSec: sayfa.seciliSsid = secili ? "" : ssid
            onBaglan: parola => sayfa.arka.baglan(ssid, parola)
            onKes: { sayfa.arka.kes(); sayfa.seciliSsid = ""; }
            onUnut: { sayfa.arka.unut(ssid); sayfa.seciliSsid = ""; }
            onAyarlar: sayfa.arka.ac("wifi-ayar")
        }
        // Yeni ağlar belirir, yer değiştirenler kayar / new rows fade in, moved rows slide
        add: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 120 } }
        remove: Transition { NumberAnimation { property: "opacity"; to: 0; duration: 90 } }
        move: Transition { NumberAnimation { property: "y"; duration: 150; easing.type: Easing.OutQuart } }
        displaced: Transition {
            NumberAnimation { property: "y"; duration: 150; easing.type: Easing.OutQuart }
            NumberAnimation { property: "opacity"; to: 1; duration: 90 }
        }
    }

    // Boş durumlar / empty states
    Column {
        anchors.centerIn: liste
        spacing: 10
        visible: liste.count === 0
        SinyalSimgesi {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 32; height: 32
            kapali: !sayfa.arka.wifiAcik
            renk: Y.saydam(Kirigami.Theme.textColor, 0.6)
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: !sayfa.arka.wifiAcik ? C.t("wifiKapali") : sayfa.arka.taraniyor ? C.t("araniyor") : C.t("agYok")
            color: Y.saydam(Kirigami.Theme.textColor, 0.7)
        }
    }

    Dugme {
        id: altBag
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 12
        anchors.bottomMargin: 10
        tur: "duz"
        text: C.t("digerWifi")
        onClicked: sayfa.arka.ac("wifi-ayar")
    }
}
