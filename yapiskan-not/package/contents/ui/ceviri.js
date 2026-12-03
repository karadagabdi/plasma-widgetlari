.pragma library
// Arayüz metinleri / UI strings. Sistem dili Türkçe ise Türkçe, değilse İngilizce.
// Turkish when the system language is Turkish, English otherwise.

var dil = Qt.locale().name.indexOf("tr") === 0 ? "tr" : "en";

var sozluk = {
    color:      { tr: "Renk",            en: "Color" },
    duplicate:  { tr: "Notu çoğalt",     en: "Duplicate note" },
    newNote:    { tr: "Yeni boş not",    en: "New empty note" },
    del:        { tr: "Notu sil",        en: "Delete note" },
    confirmDel: { tr: "Silmeyi onayla",  en: "Confirm delete" },
    placeholder:{ tr: "Not yaz…",        en: "Write a note…" }
};

function t(k) {
    var e = sozluk[k];
    return e ? e[dil] : k;
}
