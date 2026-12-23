// main.qml'deki "arka" nesnesinin sahtesi: aynı alanlar, sistem yerine bellek.
// A stand-in for main.qml's "arka" object: same fields, memory instead of the system.
import QtQuick
import "../../contents/ui/yardimci.js" as Y

QtObject {
    id: a
    // Wi-Fi
    property bool wifiVar: true
    property bool wifiAcik: true
    property string wifiAdi: "Ev_WiFi"
    property int wifiSinyal: 82
    property bool kablolu: false
    property bool ucak: false
    property bool taraniyor: false
    property string baglanilan: ""
    property string hataSsid: ""
    property string hata: ""
    property ListModel agModeli: ListModel {}
    signal baglandi(string ssid)
    // Bluetooth
    property bool btVar: true
    property bool btAcik: true
    property string btAdi: "Bluetooth Kulaklık"
    property var btCihazlar: [
        { name: "Bluetooth Kulaklık", icon: "audio-headphones", connected: true, battery: { percentage: 80 } },
        { name: "Kablosuz Fare", icon: "input-mouse", connected: false, battery: null },
        { name: "Telefon", icon: "phone", connected: false, battery: null }
    ]
    // Ses / sound
    property bool sesVar: true
    property int ses: 46
    property bool sessiz: false
    property ListModel cikisModeli: ListModel {
        ListElement { Description: "Dahili Ses Analog Stereo"; Default: true; PulseObject: 0 }
        ListElement { Description: "Bluetooth Kulaklık"; Default: false; PulseObject: 1 }
        ListElement { Description: "HDMI / DisplayPort"; Default: false; PulseObject: 2 }
    }
    // Diğerleri / others
    property bool parlaklikVar: true
    property int parlaklik: 30
    property bool geceVar: true
    property bool geceAcik: true
    property bool enerjiVar: true
    property bool enerjiTasarrufu: false
    property bool rahatsiz: false
    property bool pilVar: true
    property int pilYuzde: 77
    property bool pilSarj: true
    property bool pilTakili: true
    property bool pilDolu: false
    property real pilKalanMs: 3 * 3600000 + 20 * 60000

    property var islemler: []   // testler için çağrı günlüğü / call log for tests
    function kaydet(s) { islemler = islemler.concat([s]); }

    function aglariYukle(dizi) { Y.esitle(agModeli, dizi, "ssid"); }
    function wifiAc(b) { wifiAcik = b; kaydet("wifi " + b); }
    function tara() { kaydet("tara"); }
    function wifiSayfasi(b) { kaydet("wifiSayfasi " + b); }
    function baglan(ssid, parola) { baglanilan = ssid; kaydet("baglan " + ssid + " " + parola); }
    function kes() { kaydet("kes"); }
    function unut(ssid) { kaydet("unut " + ssid); }
    function ucakDegistir() { ucak = !ucak; }
    function btAc(b) { btAcik = b; }
    function btDegistir(c, geri) { kaydet("bt " + c.name); }
    function sesAyarla(v) { ses = Math.round(v); }
    function sessizDegistir() { sessiz = !sessiz; }
    function cikisSec(n) { for (var i = 0; i < cikisModeli.count; i++) cikisModeli.setProperty(i, "Default", i === n); }
    function parlaklikAyarla(v) { parlaklik = Math.round(v); }
    function geceDegistir() { geceAcik = !geceAcik; }
    function enerjiDegistir() { enerjiTasarrufu = !enerjiTasarrufu; }
    function rahatsizDegistir() { rahatsiz = !rahatsiz; }
    function ac(hedef) { kaydet("ac " + hedef); }
}
