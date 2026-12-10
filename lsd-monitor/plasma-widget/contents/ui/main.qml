/*
 * LSD Sistem İzleyici / LSD System Monitor — Plasma 6 masaüstü widget'ı / desktop widget
 * MX Conky "MX-LSD" temasının masaüstüne gömülü hâli: saat, işlemci halkası, RAM, disk, pil, sıcaklık.
 * Tıklayınca Dijital Saat'teki takvim açılır.
 * The MX Conky "MX-LSD" theme embedded in the desktop: clock, CPU ring, RAM, disk, battery, temperature.
 * A click opens the Digital Clock calendar.
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root
    // Masaüstünde molekül görünür, tıklayınca takvim açılır (Dijital Saat gibi)
    // The molecule sits on the desktop, a click opens the calendar (like Digital Clock)
    preferredRepresentation: compactRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    hideOnWindowDeactivate: !Plasmoid.configuration.pin

    readonly property string diskYolu: "/home"   // conky: ${fs_used /home}

    property string kullanici: ""
    property var sicaklik: null
    property var pil: null
    property int cpu: 0
    property int ram: 0
    property string disk: ""
    property date zaman: new Date()
    property date bugun: new Date()  // takvim için; yalnızca gün değişince güncellenir / for the calendar, changes only with the day
    property var oncekiCpu: null     // [toplam, boşta] / [total, idle]
    property bool hataYazildi: false // aynı hatayı 2 sn'de bir yazma / don't log the same failure every 2 s

    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'"; }
    readonly property string script: decodeURIComponent(Qt.resolvedUrl("../code/durum.py").toString().replace("file://", ""))
    readonly property string komut: "python3 " + q(script) + " " + q(diskYolu)

    // conky biçimi: 3 anlamlı basamak, ikili birimler ("6.97GiB", "89.3GiB", "123GiB")
    // conky style: 3 significant digits, binary units
    function boyutMetni(b) {
        var birimler = ["B", "KiB", "MiB", "GiB", "TiB", "PiB"], i = 0;
        while (b >= 999.5 && i < birimler.length - 1) { b /= 1024; i++; }
        return (i === 0 ? b : b.toFixed(b < 9.995 ? 2 : b < 99.95 ? 1 : 0)) + birimler[i];
    }

    function uyar(mesaj) {
        if (!hataYazildi) console.warn("lsd:", mesaj);
        hataYazildi = true;
    }

    P5Support.DataSource {
        engine: "executable"
        connectedSources: [root.komut]
        interval: 2000
        onNewData: (src, data) => {
            if (data["exit code"] !== 0) { root.uyar(data["stderr"]); return; }
            try {
                var d = JSON.parse(data["stdout"]);
                root.kullanici = d.kullanici;
                root.sicaklik = d.sicaklik;
                root.pil = d.pil;
                root.ram = d.ram;
                root.disk = d.disk === null ? "–" : root.boyutMetni(d.disk);
                if (root.oncekiCpu) {
                    var toplam = d.cpu[0] - root.oncekiCpu[0], bos = d.cpu[1] - root.oncekiCpu[1];
                    if (toplam > 0) root.cpu = Math.max(0, Math.min(100, Math.round(100 * (toplam - bos) / toplam)));
                }
                root.oncekiCpu = d.cpu;
                root.hataYazildi = false;
            } catch (e) { root.uyar(e + " " + data["stdout"]); }
        }
    }

    Timer {
        interval: 1000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            var s = new Date();
            root.zaman = s;
            if (s.toDateString() !== root.bugun.toDateString()) root.bugun = s;
        }
    }

    compactRepresentation: Yuz {
        Layout.minimumWidth: implicitWidth / 2
        Layout.minimumHeight: implicitHeight / 2
        Layout.preferredWidth: implicitWidth
        Layout.preferredHeight: implicitHeight

        kullanici: root.kullanici
        sicaklik: root.sicaklik
        pil: root.pil
        cpu: root.cpu
        ram: root.ram
        disk: root.disk
        zaman: root.zaman

        MouseArea {
            anchors.fill: parent
            // Takvim açıkken widget'a basınca Plasma onu tıklamadan önce kapatır (hideOnWindowDeactivate);
            // basış anındaki durumu saklamazsak tıklama takvimi hemen yeniden açar. Dijital Saat'teki wasExpanded.
            // While the calendar is open, pressing the widget makes Plasma close it before the click
            // (hideOnWindowDeactivate); without remembering the state at press, the click would reopen it.
            // Same as wasExpanded in Digital Clock.
            property bool acikti: false
            onPressed: acikti = root.expanded
            onClicked: root.expanded = !acikti
        }
    }

    fullRepresentation: Takvim { bugun: root.bugun; acik: root.expanded }
}
