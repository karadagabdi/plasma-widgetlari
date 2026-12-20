// Paneli sahte arka ile çizer, PNG kaydeder ve çıkar.
// Renders the panel with the fake back end, saves a PNG and quits.
//   qml tests/harness/Onizleme.qml -- <ana|wifi|wifi-parola|bluetooth|ses> /yol/cikti.png [ag.json]
// ag.json verilirse ağ listesi ag.py'nin gerçek çıktısından gelir (QML_XHR_ALLOW_FILE_READ=1 gerekir).
// With ag.json, the network list comes from real ag.py output (needs QML_XHR_ALLOW_FILE_READ=1).
import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "../../contents/ui"

Window {
    id: w
    width: 372 + 48
    height: 700
    visible: true
    color: "#202020"
    readonly property var arglar: Qt.application.arguments
    readonly property int ayrac: arglar.indexOf("--")
    readonly property string sayfaAdi: ayrac >= 0 && arglar.length > ayrac + 1 ? arglar[ayrac + 1] : "ana"
    readonly property string ciktiYolu: ayrac >= 0 && arglar.length > ayrac + 2 ? arglar[ayrac + 2] : "onizleme.png"
    readonly property string agDosyasi: ayrac >= 0 && arglar.length > ayrac + 3 ? arglar[ayrac + 3] : ""

    function gercekAglar() {
        const x = new XMLHttpRequest();
        x.open("GET", "file://" + agDosyasi, false);
        x.send();
        const d = JSON.parse(x.responseText);
        arka.wifiAdi = d.bagli || "";
        arka.wifiSinyal = d.sinyal;
        return d.aglar;
    }

    SahteArka { id: arka }

    // Plasma açılır penceresine benzer zemin / a backdrop like the Plasma popup
    Rectangle {
        id: zemin
        x: 24; y: 24
        width: panel.implicitWidth
        height: panel.implicitHeight
        radius: 8
        color: Kirigami.Theme.backgroundColor
        border.color: Qt.rgba(1, 1, 1, 0.1)
        clip: true
        Panel {
            id: panel
            anchors.fill: parent
            arka: arka
        }
    }

    Component.onCompleted: {
        arka.aglariYukle(agDosyasi ? gercekAglar() : [
            { ssid: "Ev_WiFi", sinyal: 87, guvenlik: "acik", kayitli: true, bagli: true },
            { ssid: "eduroam", sinyal: 71, guvenlik: "kurumsal", kayitli: true, bagli: false },
            { ssid: "Kafe Misafir", sinyal: 67, guvenlik: "psk", kayitli: false, bagli: false },
            { ssid: "Ofis-5G", sinyal: 44, guvenlik: "sae", kayitli: false, bagli: false },
            { ssid: "Telefonum", sinyal: 40, guvenlik: "psk", kayitli: false, bagli: false },
            { ssid: "Komsu_2.4G", sinyal: 12, guvenlik: "psk", kayitli: false, bagli: false }
        ]);
        sahneKur.start();
    }

    Timer {
        id: sahneKur
        interval: 50
        onTriggered: {
            const s = sayfaAdi;
            if (s.indexOf("wifi") === 0) panel.sayfaAc("wifi");
            else if (s === "bluetooth") panel.sayfaAc("bluetooth");
            else if (s === "ses") panel.sayfaAc("ses");
            cek.start();
        }
    }
    // Sayfa açıldıktan sonra isteğe bağlı satır seçimi / optional row selection after the page opens
    Timer {
        id: cek
        interval: 700
        onTriggered: {
            if (sayfaAdi === "wifi-parola") {
                panel.suankiSayfa.seciliSsid = "Kafe Misafir";
            }
            kaydet.start();
        }
    }
    Timer {
        id: kaydet
        interval: 600
        onTriggered: zemin.grabToImage(r => { r.saveToFile(ciktiYolu); Qt.quit(); })
    }
}
