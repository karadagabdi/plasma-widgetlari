.pragma library
// Arayüz metinleri / UI strings. Sistem dili Türkçe ise Türkçe, değilse İngilizce.
// Turkish when the system language is Turkish, English otherwise.

var dil = Qt.locale().name.indexOf("tr") === 0 ? "tr" : "en";

var sozluk = {
    ad:              { tr: "Hızlı Ayarlar",              en: "Quick Settings" },
    wifi:            { tr: "Wi‑Fi",                      en: "Wi‑Fi" },
    bluetooth:       { tr: "Bluetooth",                  en: "Bluetooth" },
    ucak:            { tr: "Uçak modu",                  en: "Airplane mode" },
    enerji:          { tr: "Enerji tasarrufu",           en: "Energy saver" },
    gece:            { tr: "Gece ışığı",                 en: "Night light" },
    rahatsiz:        { tr: "Rahatsız etmeyin",           en: "Do not disturb" },
    kablolu:         { tr: "Ethernet",                   en: "Ethernet" },
    parlaklik:       { tr: "Parlaklık",                  en: "Brightness" },
    ses:             { tr: "Ses",                        en: "Volume" },
    sesCikisi:       { tr: "Ses çıkışı",                 en: "Sound output" },
    sessiz:          { tr: "Sessiz",                     en: "Muted" },
    sesiAc:          { tr: "Sesi aç",                    en: "Unmute" },
    sesiKapat:       { tr: "Sesi kapat",                 en: "Mute" },
    geri:            { tr: "Geri",                       en: "Back" },
    yenile:          { tr: "Yenile",                     en: "Refresh" },
    ayarlar:         { tr: "Tüm ayarlar",                en: "All settings" },
    ayrinti:         { tr: "Ayrıntılar",                 en: "Details" },
    // Wi-Fi
    bagli:           { tr: "Bağlı",                      en: "Connected" },
    bagliGuvenli:    { tr: "Bağlı, güvenli",             en: "Connected, secured" },
    bagliAcik:       { tr: "Bağlı, açık",                en: "Connected, open" },
    guvenli:         { tr: "Güvenli",                    en: "Secured" },
    acikAg:          { tr: "Açık",                       en: "Open" },
    kurumsal:        { tr: "Güvenli, kurumsal",          en: "Secured, enterprise" },
    kayitli:         { tr: "Kayıtlı",                    en: "Saved" },
    baglaniyor:      { tr: "Bağlanıyor…",                en: "Connecting…" },
    baglan:          { tr: "Bağlan",                     en: "Connect" },
    kes:             { tr: "Bağlantıyı kes",             en: "Disconnect" },
    unut:            { tr: "Unut",                       en: "Forget" },
    ileri:           { tr: "İleri",                      en: "Next" },
    iptal:           { tr: "İptal",                      en: "Cancel" },
    parolaGir:       { tr: "Ağ güvenlik anahtarını girin", en: "Enter the network security key" },
    parolaGoster:    { tr: "Parolayı göster",            en: "Show password" },
    hataParola:      { tr: "Bağlanılamadı. Parola yanlış olabilir.", en: "Can't connect. The password may be wrong." },
    hataGenel:       { tr: "Bu ağa bağlanılamadı.",      en: "Can't connect to this network." },
    kurumsalAciklama:{ tr: "Bu ağ kurumsal oturum açma istiyor. Ayarlardan bağlanın.", en: "This network needs an enterprise sign-in. Connect from the settings." },
    ayarlardaAc:     { tr: "Ayarlarda aç",               en: "Open settings" },
    wifiKapali:      { tr: "Wi‑Fi kapalı",               en: "Wi‑Fi is turned off" },
    agYok:           { tr: "Ağ bulunamadı",              en: "No networks found" },
    araniyor:        { tr: "Ağlar aranıyor…",            en: "Looking for networks…" },
    digerWifi:       { tr: "Diğer Wi‑Fi ayarları",       en: "More Wi‑Fi settings" },
    internetYok:     { tr: "Bağlı değil",                en: "Not connected" },
    // Bluetooth
    btKapali:        { tr: "Bluetooth kapalı",           en: "Bluetooth is turned off" },
    btYok:           { tr: "Eşleştirilmiş cihaz yok",    en: "No paired devices" },
    eslesmis:        { tr: "Eşleştirildi",               en: "Paired" },
    cihazEkle:       { tr: "Cihaz ekle",                 en: "Add a device" },
    digerBt:         { tr: "Diğer Bluetooth ayarları",   en: "More Bluetooth settings" },
    pilYuzde:        { tr: "Pil %%1",                    en: "Battery %1%" },
    // Ses / sound
    digerSes:        { tr: "Diğer ses ayarları",         en: "More volume settings" },
    cikisYok:        { tr: "Ses çıkışı bulunamadı",      en: "No sound output found" },
    // Pil / battery
    yuzde:           { tr: "%%1",                        en: "%1%" },
    sarjOluyor:      { tr: "Şarj oluyor",                en: "Charging" },
    sarjOlmuyor:     { tr: "Takılı, şarj olmuyor",       en: "Plugged in, not charging" },
    doldu:           { tr: "Tam dolu",                   en: "Fully charged" },
    kalan:           { tr: "%1 kaldı",                   en: "%1 remaining" },
    dolmaya:         { tr: "Dolmasına %1",               en: "%1 until full" },
    saat:            { tr: "%1 sa %2 dk",                en: "%1 h %2 min" },
    dakika:          { tr: "%1 dk",                      en: "%1 min" },
    pilAyarlari:     { tr: "Güç ve pil ayarları",        en: "Power & battery settings" }
};

function t(k) {
    var e = sozluk[k];
    return e ? e[dil] : k;
}

// "%1", "%2" yerine değerleri koyar / substitutes %1, %2
function f(k) {
    var s = t(k);
    for (var i = 1; i < arguments.length; i++)
        s = s.split("%" + i).join(String(arguments[i]));
    return s;
}

function sure(ms) {
    var dk = Math.round(ms / 60000);
    if (dk < 60) return f("dakika", dk);
    return f("saat", Math.floor(dk / 60), dk % 60);
}
