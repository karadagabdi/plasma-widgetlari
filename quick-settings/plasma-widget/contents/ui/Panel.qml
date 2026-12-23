/*
 * Açılır panelin tamamı: sayfa yığını (ana sayfa ↔ Wi-Fi / Bluetooth / ses) ve altta pil + ayarlar çubuğu.
 * Alt sayfalar sağdan kayarak gelir, geri dönüşte sağa kayarak gider (Windows 11).
 * Yalnız QtQuick + Kirigami kullanır; tüm sistem erişimi "arka" nesnesindedir, böylece test sahnesi
 * sahte bir arka ile çalıştırabilir.
 * The whole popup: a page stack (main ↔ Wi-Fi / Bluetooth / sound) and a battery + settings bar below.
 * Sub-pages slide in from the right and out to the right on the way back (Windows 11).
 * Uses only QtQuick + Kirigami; all system access lives in "arka", so the test scene can run it with
 * a fake back end.
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import "ceviri.js" as C
import "yardimci.js" as Y

Item {
    id: panel
    required property QtObject arka
    property bool acik: true
    readonly property Item suankiSayfa: yigin.currentItem
    readonly property Item gorunurAlan: sahne   // testler için / for tests
    // Kutucukların altı: Windows'taki gibi alt çubuk daha koyu / footer darker, as in Windows
    readonly property bool koyuTema: Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor) === Kirigami.ColorUtils.Dark

    implicitWidth: 372
    implicitHeight: yigin.yukseklik + altCubuk.height

    // Panel kapanınca ana sayfaya dön / back to the main page when the popup closes
    onAcikChanged: if (!acik && yigin.depth > 1) { tutulanYukseklik = 0; yigin.pop(null, QQC2.StackView.Immediate); }

    function sayfaAc(ad) {
        const bilesen = ad === "wifi" ? wifiSayfasi : ad === "bluetooth" ? btSayfasi : sesSayfasi;
        yigin.push(bilesen, { enAz: anaYukseklik.value });
    }

    // Geri dönüşte pencere hemen küçülürse çıkan sayfa kısa kutuya sıkışıp kesilir. Pencere, çıkan sayfa
    // silinene kadar eski boyunda tutulur, sonra küçülür.
    // If the window shrank at once on the way back, the leaving page would be squeezed and cut off. The
    // window keeps its old height until the leaving page has faded out, then shrinks.
    property real tutulanYukseklik: 0
    function geriDon() {
        if (yigin.depth < 2) return;
        tutulanYukseklik = yigin.currentItem.istenenYukseklik;
        birak.restart();
        yigin.pop();
    }
    Timer { id: birak; interval: yigin.silinme; onTriggered: panel.tutulanYukseklik = 0 }

    // Ana sayfanın yüksekliği alt sayfalar için taban olur / the main page height is the floor for sub-pages
    QtObject {
        id: anaYukseklik
        property real value: 300
    }

    // Pencerenin görünen alanı: alt çubuğun üstünde biter ve keser. Sayfa uzayınca Plasma pencereyi bir iki
    // kare geç büyütür; o arada sayfanın altı burada gizli kalır, alt çubukla karışmaz.
    // The visible area: ends at the footer and clips. When a page grows, Plasma resizes the window a frame
    // or two later; meanwhile the page's bottom stays hidden here instead of mixing with the footer.
    Item {
        id: sahne
        anchors { left: parent.left; right: parent.right; top: parent.top; bottom: altCubuk.top }
        clip: true

        QQC2.StackView {
            id: yigin
            // Sayfalar kendi boylarını taşır (height: istenenYukseklik), StackView onları uzatıp kısaltmaz:
            // geçiş sırasında pencere boyu değişse de iki sayfanın içi yerinden oynamaz.
            // Pages carry their own height, so StackView never stretches them: when the window size changes
            // mid-transition, neither page re-lays out.
            anchors.fill: parent
            readonly property real yukseklik: Math.max(currentItem ? currentItem.istenenYukseklik : 300, panel.tutulanYukseklik)
            initialItem: AnaSayfa {
                height: istenenYukseklik
                arka: panel.arka
                onAc: ad => panel.sayfaAc(ad)
                onIstenenYukseklikChanged: anaYukseklik.value = istenenYukseklik
                Component.onCompleted: anaYukseklik.value = istenenYukseklik
            }

            // Eski sayfa hızla silinir, yeni sayfa ondan sonra belirir: ikisi üst üste görünmez.
            // The old page fades out fast and the new one appears after it: they never show on top of each other.
            readonly property int sure: 170
            readonly property int silinme: 60
            pushEnter: Transition {
                NumberAnimation { property: "x"; from: yigin.width * 0.15; to: 0; duration: yigin.sure; easing.type: Easing.OutQuart }
                SequentialAnimation {
                    PropertyAction { property: "opacity"; value: 0 }
                    PauseAnimation { duration: yigin.silinme - 10 }
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: yigin.sure - yigin.silinme; easing.type: Easing.OutCubic }
                }
            }
            pushExit: Transition {
                NumberAnimation { property: "x"; from: 0; to: -yigin.width * 0.08; duration: yigin.silinme; easing.type: Easing.InQuad }
                NumberAnimation { property: "opacity"; from: 1; to: 0; duration: yigin.silinme; easing.type: Easing.InQuad }
            }
            popEnter: Transition {
                NumberAnimation { property: "x"; from: -yigin.width * 0.08; to: 0; duration: yigin.sure; easing.type: Easing.OutQuart }
                SequentialAnimation {
                    PropertyAction { property: "opacity"; value: 0 }
                    PauseAnimation { duration: yigin.silinme - 10 }
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: yigin.sure - yigin.silinme; easing.type: Easing.OutCubic }
                }
            }
            popExit: Transition {
                NumberAnimation { property: "x"; from: 0; to: yigin.width * 0.15; duration: yigin.silinme; easing.type: Easing.InQuad }
                NumberAnimation { property: "opacity"; from: 1; to: 0; duration: yigin.silinme; easing.type: Easing.InQuad }
            }
        }
    }

    Component { id: wifiSayfasi; WifiSayfasi { height: istenenYukseklik; arka: panel.arka; onGeri: panel.geriDon() } }
    Component { id: btSayfasi; BtSayfasi { height: istenenYukseklik; arka: panel.arka; onGeri: panel.geriDon() } }
    Component { id: sesSayfasi; SesSayfasi { height: istenenYukseklik; arka: panel.arka; onGeri: panel.geriDon() } }

    // Esc: alt sayfadan geri / Esc goes back from a sub-page
    Keys.onEscapePressed: event => {
        if (yigin.depth > 1) { panel.geriDon(); event.accepted = true; }
        else event.accepted = false;
    }

    // ---- Alt çubuk: pil ve ayarlar / footer: battery and settings ----
    Rectangle {
        id: altCubuk
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 52
        color: panel.koyuTema ? Qt.rgba(0, 0, 0, 0.2) : Qt.rgba(0, 0, 0, 0.035)
        Rectangle {
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: 1
            color: Y.saydam(Kirigami.Theme.textColor, 0.08)
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 4

            // Pil: tıklayınca güç ayarları / battery: opens power settings
            Dugme {
                id: pilDugmesi
                visible: panel.arka.pilVar
                tur: "duz"
                implicitWidth: pilSatiri.implicitWidth + 20
                ipucu: panel.pilAciklamasi()
                onClicked: panel.arka.ac("pil-ayar")
                Accessible.name: C.t("pilAyarlari")
                RowLayout {
                    id: pilSatiri
                    anchors.centerIn: parent
                    spacing: 8
                    PilSimgesi {
                        implicitWidth: 24; implicitHeight: 24
                        yuzde: panel.arka.pilYuzde
                        sarj: panel.arka.pilSarj
                        renk: Kirigami.Theme.textColor
                    }
                    Text {
                        text: C.f("yuzde", panel.arka.pilYuzde)
                        color: Kirigami.Theme.textColor
                    }
                }
            }
            Item { Layout.fillWidth: true }
            Dugme {
                tur: "duz"
                simge: "configure-symbolic"
                ipucu: C.t("ayarlar")
                onClicked: panel.arka.ac("ayarlar")
                Accessible.name: C.t("ayarlar")
            }
        }
    }

    function pilAciklamasi() {
        const a = panel.arka;
        if (a.pilDolu) return C.t("doldu");
        if (a.pilSarj) return a.pilKalanMs > 0 ? C.f("dolmaya", C.sure(a.pilKalanMs)) : C.t("sarjOluyor");
        if (a.pilTakili) return C.t("sarjOlmuyor");
        return a.pilKalanMs > 0 ? C.f("kalan", C.sure(a.pilKalanMs)) : "";
    }
}
