/*
 * Hızlı Ayarlar / Quick Settings — Plasma 6 panel widget'ı / panel widget
 * Windows 11'in Hızlı Ayarlar paneli: Wi-Fi (ağ listesiyle), Bluetooth, uçak modu, enerji tasarrufu,
 * gece ışığı, rahatsız etmeyin, parlaklık, ses ve pil tek açılır pencerede.
 * Windows 11's Quick Settings: Wi-Fi (with a network list), Bluetooth, airplane mode, energy saver,
 * night light, do not disturb, brightness, volume and battery in one popup.
 *
 * Bu dosya yalnızca "arka"yı (sisteme erişen katmanı) kurar; görünüm Panel.qml ve TepsiDugmesi.qml'de.
 * This file only builds "arka" (the layer that talks to the system); the look is in Panel.qml and
 * TepsiDugmesi.qml. Wi-Fi: contents/code/ag.py (libnm), the rest: Plasma's own QML services.
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCMUtils
import org.kde.bluezqt as BluezQt
import org.kde.notificationmanager as NotificationManager
import org.kde.plasma.private.volume
import org.kde.plasma.private.brightnesscontrolplugin
import org.kde.plasma.private.batterymonitor
import org.kde.plasma.private.battery
import "ceviri.js" as C
import "yardimci.js" as Y

PlasmoidItem {
    id: root
    preferredRepresentation: compactRepresentation
    hideOnWindowDeactivate: true
    Plasmoid.status: PlasmaCore.Types.ActiveStatus

    toolTipMainText: sistem.ucak ? C.t("ucak")
                   : sistem.wifiAdi ? sistem.wifiAdi
                   : sistem.kablolu ? C.t("kablolu") : C.t("internetYok")
    toolTipSubText: {
        const satirlar = [];
        if (sistem.sesVar) satirlar.push(C.t("ses") + ": " + (sistem.sessiz ? C.t("sessiz") : C.f("yuzde", sistem.ses)));
        if (sistem.pilVar) {
            let p = C.f("pilYuzde", sistem.pilYuzde);
            if (sistem.pilDolu) p += " · " + C.t("doldu");
            else if (sistem.pilSarj) p += " · " + C.t("sarjOluyor");
            else if (!sistem.pilTakili && sistem.pilKalanMs > 0) p += " · " + C.f("kalan", C.sure(sistem.pilKalanMs));
            satirlar.push(p);
        }
        return satirlar.join("\n");
    }

    onExpandedChanged: if (root.expanded) sistem.durumIste()

    // ================= Wi-Fi: ag.py =================
    readonly property string betik: decodeURIComponent(Qt.resolvedUrl("../code/ag.py").toString().replace("file://", ""))

    P5Support.DataSource {
        id: kabuk
        engine: "executable"
        property var bekleyen: ({})
        property int sayac: 0
        // Her çağrı ayrı kaynak olsun diye sonuna sayaçlı yorum eklenir
        // A numbered comment makes every call a distinct source
        function calistir(arglar, geri) {
            const komut = "python3 -I " + Y.q(root.betik) + " " + arglar.map(Y.q).join(" ") + " #" + (++sayac);
            bekleyen[komut] = geri;
            connectSource(komut);
        }
        onNewData: (kaynak, veri) => {
            disconnectSource(kaynak);
            const geri = bekleyen[kaynak];
            delete bekleyen[kaynak];
            let d;
            try {
                d = JSON.parse(veri["stdout"]);
            } catch (e) {
                console.warn("hizliayarlar:", veri["stderr"] || e);
                d = { hata: "json" };
            }
            if (geri) geri(d);
        }
    }

    // Uygulama başlatıcı (bekleme yok) / app launcher (detached)
    P5Support.DataSource {
        id: baslatici
        engine: "executable"
        onNewData: kaynak => disconnectSource(kaynak)
        function baslat(komut) { connectSource("setsid -f " + komut + " >/dev/null 2>&1"); }
    }

    Timer {
        interval: root.expanded ? 3000 : 8000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: sistem.durumIste()
    }
    Timer {
        interval: 12000
        running: root.expanded && sistem.wifiSayfasiAcik && sistem.wifiAcik
        repeat: true
        triggeredOnStart: true
        onTriggered: sistem.tara()
    }

    // ================= Plasma servisleri / Plasma services =================
    readonly property PulseObjectFilterModel cikislar: PulseObjectFilterModel {
        filterOutInactiveDevices: true
        filterVirtualDevices: true
        sourceModel: SinkModel {}
    }

    ScreenBrightnessControl {
        id: ekranParlakligi
        isSilent: root.expanded    // panel açıkken ekran üstü göstergesi çıkmasın / no OSD while open
    }
    Instantiator {
        id: ekranlar
        model: ekranParlakligi.displays
        delegate: QtObject {
            required property string displayName
            required property int brightness
            required property int maxBrightness
        }
    }
    NightLightControl { id: geceIsigi }
    PowerProfilesControl { id: profil }
    BatteryControlModel { id: pil }
    NotificationManager.Settings { id: bildirimAyari; live: true }
    Timer {   // "rahatsız etmeyin" süresi dolunca kutucuk sönsün / let the DND tile expire
        interval: 30000; running: true; repeat: true
        onTriggered: sistem.simdi = new Date()
    }

    // ================= arka: Panel'in tek muhatabı / the panel's only counterpart =================
    QtObject {
        id: sistem

        // ---- Wi-Fi ----
        property bool wifiVar: false
        property bool wifiAcik: false
        property bool wwanAcik: true
        property string wifiAdi: ""
        property int wifiSinyal: 0
        property bool kablolu: false
        property bool taraniyor: false
        property bool wifiSayfasiAcik: false
        property string baglanilan: ""
        property string hataSsid: ""
        property string hata: ""
        property int radyoIslem: 0          // süren radyo değişikliği; o sırada yoklama durumu ezmesin
        property bool durumBekliyor: false
        property bool btOncedenAcik: true
        property ListModel agModeli: ListModel {}
        readonly property bool ucak: wifiVar && !wifiAcik && !wwanAcik
        signal baglandi(string ssid)

        function agGuncelle(d) {
            if (d.hata !== undefined) return;
            wifiVar = d.wifiVar;
            if (radyoIslem === 0) {
                wifiAcik = d.wifiAcik;
                wwanAcik = d.wwanAcik;
            }
            kablolu = d.kablolu;
            wifiAdi = d.bagli || "";
            wifiSinyal = d.sinyal;
            Y.esitle(agModeli, d.aglar, "ssid");
        }
        function durumIste() {
            if (durumBekliyor) return;
            durumBekliyor = true;
            kabuk.calistir(["durum"], d => { durumBekliyor = false; agGuncelle(d); });
        }
        function tara() {
            if (taraniyor) return;
            taraniyor = true;
            kabuk.calistir(["tara"], d => { taraniyor = false; agGuncelle(d); });
        }
        function wifiSayfasi(acik) { wifiSayfasiAcik = acik; }
        function wifiAc(acik) {
            wifiAcik = acik;
            radyoIslem++;
            kabuk.calistir(["wifi", acik ? "ac" : "kapat"], () => { radyoIslem--; durumIste(); });
        }
        function baglan(ssid, parola) {
            baglanilan = ssid;
            hataSsid = "";
            hata = "";
            kabuk.calistir(["baglan", ssid, parola ? Y.onaltilik(parola) : ""], d => {
                baglanilan = "";
                if (d.tamam) baglandi(ssid);
                else { hataSsid = ssid; hata = d.hata || "basarisiz"; }
                durumIste();
            });
        }
        function kes() { kabuk.calistir(["kes"], () => durumIste()); }
        function unut(ssid) { kabuk.calistir(["unut", ssid], () => durumIste()); }
        function ucakDegistir() {
            const ac = !ucak;
            wifiAcik = !ac;
            wwanAcik = !ac;
            radyoIslem++;
            kabuk.calistir(["ucak", ac ? "ac" : "kapat"], () => { radyoIslem--; durumIste(); });
            // Windows gibi: Bluetooth'u da kapat, çıkınca önceki hâline döndür
            // Like Windows: turn Bluetooth off too and restore it afterwards
            if (ac) { btOncedenAcik = btAcik; if (btAcik) btAc(false); }
            else if (btOncedenAcik) btAc(true);
        }

        // ---- Bluetooth ----
        readonly property bool btVar: BluezQt.Manager.adapters.length > 0 || BluezQt.Manager.bluetoothBlocked
        readonly property bool btAcik: BluezQt.Manager.bluetoothOperational
        // Eşleştirilmiş cihazlar, bağlı olanlar önce (liste özelliği: dizi yöntemlerine güvenmeden kopyala)
        // Paired devices, connected first (a list property: copy without relying on array methods)
        readonly property var btCihazlar: {
            const liste = BluezQt.Manager.devices, sonuc = [];
            for (let i = 0; i < liste.length; i++) if (liste[i].paired) sonuc.push(liste[i]);
            return sonuc.sort((a, b) => (b.connected - a.connected) || a.name.localeCompare(b.name));
        }
        readonly property string btAdi: BluezQt.Manager.connectedDevices.length > 0 ? BluezQt.Manager.connectedDevices[0].name : ""
        function btAc(acik) {
            BluezQt.Manager.bluetoothBlocked = !acik;
            BluezQt.Manager.adapters.forEach(a => a.powered = acik);
        }
        function btDegistir(cihaz, geri) {
            const cagri = cihaz.connected ? cihaz.disconnectFromDevice() : cihaz.connectToDevice();
            cagri.finished.connect(c => geri(c.error ? c.errorText : ""));
        }

        // ---- Ses / sound ----
        readonly property var sink: PreferredDevice.sink
        readonly property bool sesVar: !!sink && sink.name !== "auto_null"
        readonly property int ses: sesVar ? Math.round(sink.volume / PulseAudio.NormalVolume * 100) : 0
        readonly property bool sessiz: sesVar ? sink.muted : true
        readonly property var cikisModeli: root.cikislar
        function sesAyarla(v) {
            if (!sesVar) return;
            v = Math.max(0, Math.min(100, v));
            sink.volume = Math.round(PulseAudio.NormalVolume * v / 100);
            if (sink.muted && v > 0) sink.muted = false;
        }
        function sessizDegistir() { if (sesVar) sink.muted = !sink.muted; }
        function cikisSec(nesne) { if (nesne) nesne.default = true; }

        // ---- Parlaklık / brightness ----
        readonly property QtObject ekran: ekranlar.count > 0 ? ekranlar.objectAt(0) : null
        readonly property bool parlaklikVar: ekranParlakligi.isBrightnessAvailable && ekran !== null && ekran.maxBrightness > 0
        readonly property int parlaklik: parlaklikVar ? Math.round(100 * ekran.brightness / ekran.maxBrightness) : 0
        function parlaklikAyarla(v) {
            if (!parlaklikVar) return;
            ekranParlakligi.setBrightness(ekran.displayName, Math.max(1, Math.round(v * ekran.maxBrightness / 100)));
        }

        // ---- Gece ışığı / night light ----
        readonly property bool geceVar: geceIsigi.available
        readonly property bool geceAcik: geceIsigi.enabled && !geceIsigi.inhibited
        function geceDegistir() {
            if (!geceIsigi.enabled) ac("gece-ayar");   // ayarlarda kapalıysa oraya götür / off in settings: go there
            else geceIsigi.toggleInhibition();
        }

        // ---- Enerji tasarrufu / energy saver ----
        property string oncekiProfil: "balanced"
        readonly property bool enerjiVar: profil.isPowerProfileDaemonInstalled && profil.profiles.length > 0
        readonly property bool enerjiTasarrufu: profil.activeProfile === "power-saver"
        function enerjiDegistir() {
            if (enerjiTasarrufu) {
                profil.setProfile(oncekiProfil);
            } else {
                oncekiProfil = profil.activeProfile || "balanced";
                profil.setProfile("power-saver");
            }
        }

        // ---- Rahatsız etmeyin / do not disturb ----
        property date simdi: new Date()
        readonly property bool rahatsiz: {
            const t = bildirimAyari.notificationsInhibitedUntil;
            return !!t && !isNaN(t.getTime()) && t.getTime() > simdi.getTime();
        }
        function rahatsizDegistir() {
            if (rahatsiz) {
                bildirimAyari.notificationsInhibitedUntil = undefined;
                bildirimAyari.revokeApplicationInhibitions();
            } else {
                const t = new Date();
                t.setFullYear(t.getFullYear() + 1);   // Plasma'daki "kapatana dek" / Plasma's "until turned off"
                bildirimAyari.notificationsInhibitedUntil = t;
            }
            bildirimAyari.save();
            simdi = new Date();
        }

        // ---- Pil / battery ----
        readonly property bool pilVar: pil.hasInternalBatteries
        readonly property int pilYuzde: pil.percent
        readonly property bool pilTakili: pil.pluggedIn
        readonly property bool pilSarj: pil.state === BatteryControlModel.Charging
        readonly property bool pilDolu: pil.pluggedIn && pil.state === BatteryControlModel.FullyCharged
        readonly property real pilKalanMs: pil.smoothedRemainingMsec

        // ---- Ayarlar / settings ----
        function ac(hedef) {
            const kcm = {
                "bt-ayar": "kcm_bluetooth",
                "ses-ayar": "kcm_pulseaudio",
                "pil-ayar": "kcm_powerdevilprofilesconfig",
                "gece-ayar": "kcm_nightlight"
            }[hedef];
            if (kcm) KCMUtils.KCMLauncher.openSystemSettings(kcm);
            else if (hedef === "wifi-ayar") baslatici.baslat("nm-connection-editor");
            else if (hedef === "bt-ekle") baslatici.baslat("bluedevil-wizard");
            else baslatici.baslat("systemsettings");
            root.expanded = false;
        }
    }

    compactRepresentation: TepsiDugmesi {
        arka: sistem
        acik: root.expanded
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth
        onTiklandi: oncedenAcik => root.expanded = !oncedenAcik
    }

    fullRepresentation: PlasmaExtras.Representation {
        collapseMarginsHint: true
        Layout.preferredWidth: panel.implicitWidth
        Layout.minimumWidth: panel.implicitWidth
        Layout.maximumWidth: panel.implicitWidth
        Layout.preferredHeight: panel.implicitHeight
        Layout.minimumHeight: panel.implicitHeight
        Layout.maximumHeight: panel.implicitHeight
        contentItem: Panel {
            id: panel
            arka: sistem
            acik: root.expanded
            focus: true
        }
    }
}
