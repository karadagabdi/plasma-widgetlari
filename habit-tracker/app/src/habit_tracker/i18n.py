"""UI strings: Turkish when the system language is Turkish, English otherwise.
Same texts as the Plasma widget's ceviri.js, plus the app's own."""
from PySide6.QtCore import QLocale

STRINGS = {
    "tr": {
        "appName": "Alışkanlık Takibi",
        "prevPeriod": "Önceki dönem",
        "thisWeek": "Bu hafta",
        "nextPeriod": "Sonraki dönem",
        "edit": "Düzenle",
        "doneEditing": "Düzenlemeyi bitir",
        "removeDay": "Son günü (sütunu) çıkar",
        "addDay": "Gün (sütun) ekle",
        "deleteHabit": "Alışkanlığı sil",
        "confirmDel": "Onaylamak için tekrar tıkla",
        "sure": "Sil?",
        "newHabit": "Yeni alışkanlık adı…",
        "addRow": "Satır ekle",
        "noHabits": "Henüz alışkanlık yok",
        "noHabitsHelp": "✏️ simgesine bas ve ilk alışkanlığını ekle.",
        "cantRead": "Klasör okunamadı",
        "cantReadHelp": "Ayarlardan alışkanlık klasörünü kontrol et.",
        "configure": "Yapılandır…",
        "folder": "Alışkanlık klasörü:",
        "folderHint": "Boş bırakırsan uygulama kendi klasörünü kullanır. Obsidian kullanıyorsan Habit Tracker 21 eklentisinin klasörünü seçebilirsin; işaretler iki yönde eşitlenir.",
        "useDefault": "Varsayılan klasör",
        "table": "Obsidian tablosu:",
        "tableHint": "İsteğe bağlı. Seçtiğin Obsidian notu (.md) ya da canvas'ı (.canvas) içinde bu klasörü gösteren Habit Tracker 21 tabloları, uygulamada gün eklediğinde, çıkardığında ya da tarihte gezdiğinde aynı tarih aralığına güncellenir.",
        "noTable": "Tabloyu bağlama",
        "color": "İşaret rengi:",
        "days": "Gösterilen gün sayısı:",
        "settings": "Ayarlar",
        "quit": "Çıkış",
        "startAtLogin": "Oturum açılınca başlat",
        "choose": "Seç…",
        "gnomeTitle": "GNOME eklentisi gerekli",
        "gnomeBody": "Tablonun masaüstüne yapışık kalması için Habit Tracker GNOME eklentisini kur. Adımlar README'de.",
        "ok": "Tamam",
        "version": "Sürüm",
    },
    "en": {
        "appName": "Habit Tracker",
        "prevPeriod": "Previous period",
        "thisWeek": "This week",
        "nextPeriod": "Next period",
        "edit": "Edit",
        "doneEditing": "Done editing",
        "removeDay": "Remove last day (column)",
        "addDay": "Add day (column)",
        "deleteHabit": "Delete habit",
        "confirmDel": "Click again to confirm",
        "sure": "Delete?",
        "newHabit": "New habit name…",
        "addRow": "Add row",
        "noHabits": "No habits yet",
        "noHabitsHelp": "Press ✏️ and add your first habit.",
        "cantRead": "Can't read the folder",
        "cantReadHelp": "Check the habit folder in the settings.",
        "configure": "Configure…",
        "folder": "Habit folder:",
        "folderHint": "Leave empty to use the app's own folder. If you use Obsidian, pick the folder of the Habit Tracker 21 plugin and marks sync both ways.",
        "useDefault": "Default folder",
        "table": "Obsidian table:",
        "tableHint": "Optional. Habit Tracker 21 tables showing this folder inside the chosen Obsidian note (.md) or canvas (.canvas) follow the app: adding or removing days or moving through dates updates their date range too.",
        "noTable": "Don't link a table",
        "color": "Mark color:",
        "days": "Days shown:",
        "settings": "Settings",
        "quit": "Quit",
        "startAtLogin": "Start at login",
        "choose": "Choose…",
        "gnomeTitle": "GNOME extension needed",
        "gnomeBody": "To keep the table stuck to the desktop, install the Habit Tracker GNOME extension. The steps are in the README.",
        "ok": "OK",
        "version": "Version",
    },
}


def pick_lang(locale_name: str) -> str:
    return "tr" if locale_name.startswith("tr") else "en"


LANG = pick_lang(QLocale.system().name())


def t(key: str) -> str:
    return STRINGS[LANG].get(key, key)
