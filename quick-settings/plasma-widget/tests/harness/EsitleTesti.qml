// yardimci.js esitle() testi: sonuç sırası, satır nesnelerinin korunması, ekleme/silme.
// Test of yardimci.js esitle(): resulting order, delegates kept, inserts/removals.
//   qml tests/harness/EsitleTesti.qml   → "TAMAM" ya da hata satırları; çıkış kodu 0/1
import QtQuick
import "../../contents/ui/yardimci.js" as Y

Item {
    ListModel { id: m }
    // Model satırlarına bağlı nesneler: esitle satırı yeniden yaratırsa sayılar artar
    // Objects tied to model rows: if esitle recreated a row, the count would rise
    property int yaratilan: 0
    Instantiator { model: m; delegate: QtObject { Component.onCompleted: yaratilan++ } }

    function adlar() { const a = []; for (let i = 0; i < m.count; i++) a.push(m.get(i).ssid); return a.join(","); }
    function n(ssid, sinyal) { return { ssid: ssid, sinyal: sinyal }; }

    Component.onCompleted: {
        const hatalar = [];
        function bekle(ad, gercek, beklenen) { if (gercek !== beklenen) hatalar.push(ad + ": " + gercek + " ≠ " + beklenen); }

        Y.esitle(m, [n("A", 1), n("B", 2), n("C", 3)], "ssid");
        bekle("ilk", adlar(), "A,B,C");
        bekle("ilk yaratilan", yaratilan, 3);

        Y.esitle(m, [n("C", 9), n("A", 1), n("B", 2)], "ssid");
        bekle("tasima", adlar(), "C,A,B");
        bekle("tasima yeniden yaratmadi", yaratilan, 3);
        bekle("deger guncellendi", m.get(0).sinyal, 9);

        Y.esitle(m, [n("A", 1), n("D", 4)], "ssid");
        bekle("ekle-sil", adlar(), "A,D");
        bekle("yalniz D yaratildi", yaratilan, 4);

        Y.esitle(m, [], "ssid");
        bekle("bosalt", m.count, 0);

        bekle("onaltilik", Y.onaltilik("çğ'\" x"), "c3a7c49f272220" + "78");
        bekle("seviye", [0, 1, 25, 50, 75].map(Y.seviye).join(""), "01234");

        if (hatalar.length) { hatalar.forEach(h => console.log("HATA " + h)); Qt.exit(1); }
        else { console.log("TAMAM"); Qt.quit(); }
    }
}
