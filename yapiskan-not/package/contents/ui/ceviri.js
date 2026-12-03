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
    placeholder:{ tr: "Not yaz…",        en: "Write a note…" },
    untitled:   { tr: "Not",             en: "Note" },
    general:    { tr: "Genel",           en: "General" },
    notesDir:   { tr: "Not klasörü:",    en: "Notes folder:" },
    notesHint:  { tr: "İsteğe bağlı. Bir klasör seçersen not, oraya ilk satırının adıyla bir .md dosyası olarak kaydedilir ve dosyayla iki yönlü eşitlenir (ör. Obsidian kasandaki bir klasör). Boş bırakırsan not yalnızca widget'ta saklanır. Çoğaltılan notlar aynı klasörü kullanır.",
                  en: "Optional. Pick a folder and the note is saved there as a .md file named after its first line, kept in sync both ways (e.g. a folder in your Obsidian vault). Leave empty to keep the note only in the widget. Duplicated notes use the same folder." },
    noFolder:   { tr: "Yalnızca widget'ta sakla", en: "Keep in the widget only" },
    linkedFile: { tr: "Bağlı dosya:",    en: "Linked file:" }
};

function t(k) {
    var e = sozluk[k];
    return e ? e[dil] : k;
}
