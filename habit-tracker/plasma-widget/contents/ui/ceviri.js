.pragma library
// Arayüz metinleri / UI strings. Sistem dili Türkçe ise Türkçe, değilse İngilizce.
// Turkish when the system language is Turkish, English otherwise.

var dil = Qt.locale().name.indexOf("tr") === 0 ? "tr" : "en";
var yerel = Qt.locale(dil === "tr" ? "tr_TR" : "en_US");

var sozluk = {
    prevPeriod:   { tr: "Önceki dönem",            en: "Previous period" },
    thisWeek:     { tr: "Bu hafta",                en: "This week" },
    nextPeriod:   { tr: "Sonraki dönem",           en: "Next period" },
    edit:         { tr: "Düzenle",                 en: "Edit" },
    doneEditing:  { tr: "Düzenlemeyi bitir",       en: "Done editing" },
    removeDay:    { tr: "Son günü (sütunu) çıkar", en: "Remove last day (column)" },
    addDay:       { tr: "Gün (sütun) ekle",        en: "Add day (column)" },
    deleteHabit:  { tr: "Alışkanlığı sil",         en: "Delete habit" },
    confirmDel:   { tr: "Onaylamak için tekrar tıkla", en: "Click again to confirm" },
    sure:         { tr: "Sil?",                    en: "Delete?" },
    newHabit:     { tr: "Yeni alışkanlık adı…",    en: "New habit name…" },
    addRow:       { tr: "Satır ekle",              en: "Add row" },
    noHabits:     { tr: "Henüz alışkanlık yok",    en: "No habits yet" },
    noHabitsHelp: { tr: "✏️ simgesine bas ve ilk alışkanlığını ekle.", en: "Press ✏️ and add your first habit." },
    cantRead:     { tr: "Klasör okunamadı",        en: "Can't read the folder" },
    cantReadHelp: { tr: "Ayarlardan alışkanlık klasörünü kontrol et.", en: "Check the habit folder in the settings." },
    configure:    { tr: "Yapılandır…",             en: "Configure…" },
    // ayarlar / settings
    general:      { tr: "Genel",                   en: "General" },
    folder:       { tr: "Alışkanlık klasörü:",     en: "Habit folder:" },
    folderHint:   { tr: "Boş bırakırsan widget kendi klasörünü kullanır (~/.local/share/plasma-habit-tracker). Obsidian kullanıyorsan Habit Tracker 21 eklentisinin klasörünü seçebilirsin; işaretler iki yönde eşitlenir.",
                    en: "Leave empty to use the widget's own folder (~/.local/share/plasma-habit-tracker). If you use Obsidian, pick the folder of the Habit Tracker 21 plugin and marks sync both ways." },
    useDefault:   { tr: "Varsayılan klasörü kullan", en: "Use default folder" },
    table:        { tr: "Obsidian tablosu:",       en: "Obsidian table:" },
    tableHint:    { tr: "İsteğe bağlı. Seçtiğin Obsidian notu (.md) ya da canvas'ı (.canvas) içinde bu klasörü gösteren Habit Tracker 21 tabloları, widget'ta gün eklediğinde, çıkardığında ya da tarihte gezdiğinde aynı tarih aralığına güncellenir.",
                    en: "Optional. Habit Tracker 21 tables showing this folder inside the chosen Obsidian note (.md) or canvas (.canvas) follow the widget: adding or removing days or moving through dates updates their date range too." },
    noTable:      { tr: "Tabloyu bağlama",         en: "Don't link a table" },
    color:        { tr: "İşaret rengi:",           en: "Mark color:" },
    days:         { tr: "Gösterilen gün sayısı:",  en: "Days shown:" }
};

function t(k) {
    var e = sozluk[k];
    return e ? e[dil] : k;
}

function gunKisa(tarih) {
    return yerel.dayName(tarih.getDay(), 1 /* Locale.ShortFormat */);
}

function ay(m) {
    return yerel.standaloneMonthName(m, 0 /* Locale.LongFormat */);
}

// "1–7 Kasım" / "November 1–7", "29 Kasım – 5 Aralık" / "November 29 – December 5"
function aralik(a, b) {
    var ayniAy = a.getMonth() === b.getMonth() && a.getFullYear() === b.getFullYear();
    var tek = a.getTime() === b.getTime();
    if (dil === "tr") {
        if (tek) return a.getDate() + " " + ay(a.getMonth());
        if (ayniAy) return a.getDate() + "–" + b.getDate() + " " + ay(a.getMonth());
        return a.getDate() + " " + ay(a.getMonth()) + " – " + b.getDate() + " " + ay(b.getMonth());
    }
    if (tek) return ay(a.getMonth()) + " " + a.getDate();
    if (ayniAy) return ay(a.getMonth()) + " " + a.getDate() + "–" + b.getDate();
    return ay(a.getMonth()) + " " + a.getDate() + " – " + ay(b.getMonth()) + " " + b.getDate();
}
