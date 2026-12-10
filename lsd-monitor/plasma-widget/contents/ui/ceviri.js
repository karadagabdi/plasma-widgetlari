.pragma library
// Arayüz metinleri / UI strings. Sistem dili Türkçe ise Türkçe, değilse İngilizce (conky temasındaki gibi).
// Turkish when the system language is Turkish, English otherwise (as in the conky theme).

var dil = Qt.locale().name.indexOf("tr") === 0 ? "tr" : "en";

var sozluk = {
    temperature: { tr: "Sıcaklık:", en: "Temperature:" },
    battery:     { tr: "Pil",       en: "Battery" },
    disk:        { tr: "Disk",      en: "HDused" }
};

function t(k) {
    var e = sozluk[k];
    return e ? e[dil] : k;
}
