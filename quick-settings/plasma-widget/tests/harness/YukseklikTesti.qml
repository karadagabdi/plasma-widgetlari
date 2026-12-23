// Wi-Fi sayfası ana sayfadan uzundur; açılınca Plasma pencereyi bir iki kare geç büyütür. Bu sırada:
//  - ana sayfa uzayıp içi aralanmamalı (sayfalar kendi boyunu taşır),
//  - Wi-Fi sayfası baştan kendi boyunda olmalı, fazlası alt çubuğun üstünde kesilmeli,
//  - iki sayfa hiçbir anda birlikte görünmemeli (üst üste binme),
//  - geri dönüşte pencere, Wi-Fi sayfası silinene kadar küçülmemeli (yoksa sayfa kısa kutuya sıkışıp kesilir).
// Panel önce ana sayfa boyunda tutulur, geçiş başladıktan sonra büyütülür: Plasma'nın gecikmesi taklit edilir.
// The Wi-Fi page is taller than the main page; Plasma grows the window a frame or two after it opens.
// Meanwhile the main page must not stretch, the Wi-Fi page must have its own height from the start
// (clipped above the footer), the two pages must never be visible at the same time, and on the way
// back the window must not shrink while the Wi-Fi page is still visible (it would be cut off).
//   qml tests/harness/YukseklikTesti.qml   → "TAMAM" ya da hata; çıkış kodu 0/1
import QtQuick
import QtQuick.Window
import "../../contents/ui"

Window {
    width: 400; height: 700; visible: true
    SahteArka { id: arka }
    Panel { id: panel; width: 372; arka: arka }
    readonly property int altCubuk: 52
    property Item ana
    property real anaBoy: 0
    property real t0: 0
    property var hatalar: []
    function hata(m) { if (hatalar.indexOf(m) < 0) hatalar.push(m); }

    Component.onCompleted: {
        const aglar = [];
        for (let i = 0; i < 8; i++) aglar.push({ ssid: "Ag" + i, sinyal: 90 - i * 10, guvenlik: "psk", kayitli: false, bagli: false });
        arka.aglariYukle(aglar);
        panel.height = panel.implicitHeight;          // ana sayfa boyu; bağlama değil, sabit / fixed, not bound
        bekle.start();
    }
    Timer {
        id: bekle; interval: 200
        onTriggered: {
            ana = panel.suankiSayfa; anaBoy = ana.height;
            t0 = Date.now();
            panel.sayfaAc("wifi");
            const w = panel.suankiSayfa;
            const alan = panel.gorunurAlan;
            if (!(panel.implicitHeight > panel.height)) hata("Wi-Fi sayfası ana sayfadan uzun olmalı: " + panel.implicitHeight + " ≤ " + panel.height);
            if (Math.abs(w.height - w.istenenYukseklik) > 0.5) hata("Wi-Fi sayfası kendi boyunda değil: " + w.height + " ≠ " + w.istenenYukseklik);
            const alanAlti = alan.mapToItem(panel, 0, alan.height).y;
            if (!alan.clip || alanAlti > panel.height - altCubuk + 0.5) hata("görünür alan alt çubuğun altına taşıyor: " + alanAlti);
            ornek.start();
        }
    }
    // Geçiş boyunca örnekle; 60 ms sonra pencereyi büyüt / sample during the transition; grow the window after 60 ms
    Timer {
        id: ornek; interval: 5; repeat: true
        onTriggered: {
            const dt = Date.now() - t0;
            if (dt > 60 && panel.height !== panel.implicitHeight) panel.height = panel.implicitHeight;
            const w = panel.suankiSayfa;
            if (ana && Math.abs(ana.height - anaBoy) > 0.5) hata("ana sayfa geçişte uzadı: " + anaBoy + " → " + ana.height);
            if (ana && ana.visible && ana.opacity > 0.05 && w.opacity > 0.05)
                hata("iki sayfa birlikte görünüyor (" + dt + " ms: ana " + ana.opacity.toFixed(2) + ", wifi " + w.opacity.toFixed(2) + ")");
            if (dt > 500) { stop(); geriBasla(); }
        }
    }
    // Geri dönüş: Plasma pencereyi hemen boyutlandırır, burada da panel boyu bağlanır.
    // Back: Plasma resizes the window at once, so the panel height is bound here.
    property Item wifi
    function geriBasla() {
        panel.height = Qt.binding(() => panel.implicitHeight);
        wifi = panel.suankiSayfa;
        t0 = Date.now();
        wifi.geri();
        geriOrnek.start();
    }
    Timer {
        id: geriOrnek; interval: 5; repeat: true
        onTriggered: {
            const dt = Date.now() - t0;
            if (wifi && wifi.visible && wifi.opacity > 0.05) {
                const gorunen = panel.gorunurAlan.height;
                if (gorunen + 0.5 < wifi.height) hata("geri dönüşte pencere erken küçüldü, Wi-Fi sayfası kesiliyor (" + dt + " ms: " + gorunen + " < " + wifi.height + ")");
                if (ana.opacity > 0.05) hata("geri dönüşte iki sayfa birlikte görünüyor (" + dt + " ms)");
            }
            if (dt > 500) {
                stop();
                if (Math.abs(panel.implicitHeight - (anaBoy + altCubuk)) > 0.5) hata("geri dönüşten sonra pencere ana sayfa boyuna dönmedi: " + panel.implicitHeight);
                bitir();
            }
        }
    }
    function bitir() {
        if (hatalar.length) { hatalar.forEach(h => console.log("HATA " + h)); Qt.exit(1); }
        else { console.log("TAMAM"); Qt.quit(); }
    }
}
