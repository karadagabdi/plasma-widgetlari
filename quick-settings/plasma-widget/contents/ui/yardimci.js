.pragma library
// Ortak yardımcılar / shared helpers (main.qml ve test sahnesi / and the test scene)

// Bir ListModel'i yeni diziyle yerinde eşitler: satırlar yeniden yaratılmaz, böylece açık satır,
// yazılmakta olan parola ve kaydırma konumu korunur; taşımalar animasyonlu görünür.
// Syncs a ListModel with a new array in place: delegates are not recreated, so an expanded row,
// a half-typed password and the scroll position survive, and moves animate.
function esitle(model, dizi, anahtar) {
    for (var i = 0; i < dizi.length; i++) {
        var j = -1;
        for (var k = i; k < model.count; k++) {
            if (model.get(k)[anahtar] === dizi[i][anahtar]) { j = k; break; }
        }
        if (j === -1) {
            model.insert(i, dizi[i]);
        } else {
            if (j !== i) model.move(j, i, 1);
            model.set(i, dizi[i]);
        }
    }
    if (model.count > dizi.length) model.remove(dizi.length, model.count - dizi.length);
}

// UTF-8 metni onaltılığa çevirir (ag.py parola_coz'un tersi) / UTF-8 text to hex (inverse of ag.py parola_coz)
function onaltilik(metin) {
    var k = encodeURIComponent(metin), s = "";
    for (var i = 0; i < k.length; i++) {
        if (k[i] === "%") { s += k.substr(i + 1, 2).toLowerCase(); i += 2; }
        else s += ("0" + k.charCodeAt(i).toString(16)).slice(-2);
    }
    return s;
}

// Kabuk için tek tırnak / single-quote for the shell
function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'"; }

// Metin rengini saydamlıkla / a colour with alpha
function saydam(renk, a) { return Qt.rgba(renk.r, renk.g, renk.b, a); }

// 0-100 sinyal → 0-4 çubuk / signal to bars
function seviye(sinyal) {
    return sinyal >= 75 ? 4 : sinyal >= 50 ? 3 : sinyal >= 25 ? 2 : sinyal > 0 ? 1 : 0;
}
