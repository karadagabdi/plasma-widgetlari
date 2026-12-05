"""UI strings: Turkish when the system language is Turkish, English otherwise."""
from PySide6.QtCore import QLocale

STRINGS = {
    "tr": {
        "appName": "Yapışkan Not",
        "color": "Renk",
        "duplicate": "Notu çoğalt",
        "newNote": "Yeni boş not",
        "del": "Notu sil",
        "confirmDel": "Silmeyi onayla",
        "placeholder": "Not yaz…",
        "untitled": "Not",
        "notesDir": "Not klasörü:",
        "notesHint": "Notlar bu klasöre ilk satırlarının adıyla .md dosyası olarak kaydedilir ve dosyayla iki yönlü eşitlenir (ör. Obsidian kasandaki bir klasör).",
        "settings": "Ayarlar",
        "quit": "Çıkış",
        "startAtLogin": "Oturum açılınca başlat",
        "choose": "Seç…",
        "useDefault": "Varsayılan klasör",
        "folderError": "Not klasörüne yazılamıyor:",
        "gnomeTitle": "GNOME eklentisi gerekli",
        "gnomeBody": "Notların masaüstüne yapışık kalması için Sticky Notes GNOME eklentisini kur. Adımlar README'de.",
        "ok": "Tamam",
        "version": "Sürüm",
    },
    "en": {
        "appName": "Sticky Notes",
        "color": "Color",
        "duplicate": "Duplicate note",
        "newNote": "New empty note",
        "del": "Delete note",
        "confirmDel": "Confirm delete",
        "placeholder": "Write a note…",
        "untitled": "Note",
        "notesDir": "Notes folder:",
        "notesHint": "Notes are saved in this folder as .md files named after their first line and kept in sync both ways (e.g. a folder in your Obsidian vault).",
        "settings": "Settings",
        "quit": "Quit",
        "startAtLogin": "Start at login",
        "choose": "Choose…",
        "useDefault": "Default folder",
        "folderError": "Can't write to the notes folder:",
        "gnomeTitle": "GNOME extension needed",
        "gnomeBody": "To keep your notes stuck to the desktop, install the Sticky Notes GNOME extension. The steps are in the README.",
        "ok": "OK",
        "version": "Version",
    },
}


def pick_lang(locale_name: str) -> str:
    return "tr" if locale_name.startswith("tr") else "en"


LANG = pick_lang(QLocale.system().name())


def t(key: str) -> str:
    return STRINGS[LANG].get(key, key)
