/*
 * LSD molekülü yüzü / LSD molecule face.
 * Plasma'ya bağlı değil (yalnızca QtQuick), düz Qt ile önizlenebilir.
 * Plasma-free (QtQuick only), so it can be previewed with plain Qt.
 *
 * Yerleşim, MX Conky "MX-LSD" temasının (charley166) pencere koordinatlarından ölçüldü;
 * tasarım alanı conky penceresinin 10 px sağından başlar, bu yüzden x'ler lua'dakinden 10 eksiktir.
 * W x H tasarım alanı, widget hangi boyuttaysa oranı korunarak k katsayısıyla ölçeklenir.
 * Layout measured from the MX Conky "MX-LSD" theme (charley166) window coordinates;
 * the design area starts 10 px into the conky window, so x values are 10 less than in the lua.
 * A W x H design area, scaled by k to whatever size the widget has, keeping the aspect ratio.
 */
import QtQuick
import "ceviri.js" as C

Item {
    id: yuz

    // Gösterilen değerler / shown values
    property string kullanici: ""
    property var sicaklik: null      // °C ya da null / or null
    property var pil: null           // % ya da null / or null
    property int cpu: 0              // %
    property int ram: 0              // %
    property string disk: ""         // "89.3GiB"
    property date zaman: new Date()

    readonly property color vurgu: "#00d9ff"
    readonly property color beyaz: "#ffffff"
    // lsd_rings.lua temp_colour: 65 °C ve üstü kırmızı / red from 65 °C
    readonly property int sicakEsik: 65
    readonly property color sicakRenk: "#ff0000"

    readonly property real tasW: 266
    readonly property real tasH: 420
    readonly property real k: Math.min(width / tasW, height / tasH)

    implicitWidth: tasW
    implicitHeight: tasH

    // İki dosya da "Zekton" ailesini kaydeder; kalın yüzü font.bold seçer.
    // Yoksa (hazirla.sh bulamadıysa) sistem yazı tipi kullanılır.
    // Both files register the "Zekton" family; font.bold picks the bold face.
    // If missing (hazirla.sh found none), the system font is used.
    FontLoader { id: zekton; source: "../fonts/Zekton.ttf" }
    FontLoader { source: "../fonts/Zekton_Bold.ttf" }

    // conky: %p boşsa (24 saat) %H:%M, değilse %I:%M
    // conky: %H:%M when the locale has no AM/PM, %I:%M otherwise
    readonly property bool onIkiSaat: /a/i.test(Qt.locale().timeFormat(Locale.ShortFormat))
    readonly property string saatMetni: {
        function iki(n) { return n < 10 ? "0" + n : "" + n; }
        var s = zaman.getHours();
        return iki(onIkiSaat ? (s % 12 || 12) : s) + ":" + iki(zaman.getMinutes());
    }

    // Tasarım alanı, widget'ın ortasında / design area, centred in the widget
    Item {
        id: sahne
        width: yuz.tasW * yuz.k
        height: yuz.tasH * yuz.k
        anchors.centerIn: parent

        Image {
            x: 5 * yuz.k; y: 5 * yuz.k
            width: 255 * yuz.k; height: 412 * yuz.k
            source: "../images/lsd.png"
            smooth: true
            mipmap: true
        }

        // Metin: sol kenarı ya da ortası px'te, taban çizgisi b'de (tasarım birimi)
        // Text: left edge or centre at px, baseline at b (design units)
        component Yazi: Text {
            property real px: 0
            property real b: 0
            property real boyut: 12
            property bool kalin: true
            property bool ortala: false
            x: px * yuz.k - (ortala ? implicitWidth / 2 : 0)
            y: b * yuz.k - baselineOffset
            color: yuz.beyaz
            font.family: zekton.name
            font.bold: kalin
            font.pixelSize: Math.max(1, boyut * yuz.k)
            renderType: Text.QtRendering
        }

        // Uzun adlar, sağ kenara kalan 88 birime sığacak kadar küçülür
        // Long names shrink to fit the 88 units left before the right edge
        Yazi {
            readonly property real genislik: 88
            px: 175; b: 15; color: yuz.vurgu; text: yuz.kullanici
            boyut: Math.min(16, 16 * genislik / Math.max(1, olcu.advanceWidth))
            TextMetrics { id: olcu; text: yuz.kullanici; font.family: zekton.name; font.bold: true; font.pixelSize: 16 }
        }

        Yazi { px: 85; b: 61; ortala: true; kalin: false; text: C.t("temperature") }
        Yazi {
            px: 85; b: 85; ortala: true
            text: (yuz.sicaklik === null ? "–" : yuz.sicaklik) + "°C"
            color: yuz.sicaklik !== null && yuz.sicaklik >= yuz.sicakEsik ? yuz.sicakRenk : yuz.beyaz
        }

        Yazi { px: 0; b: 184; boyut: 40; text: yuz.saatMetni }

        Yazi { px: 177; b: 192; ortala: true; text: C.t("battery") }
        Yazi { px: 177; b: 208; ortala: true; text: (yuz.pil === null ? "–" : yuz.pil) + "%" }

        Yazi { px: 51; b: 272; ortala: true; text: "CPU" }

        Yazi { px: 132; b: 267; ortala: true; text: "RAM" }
        Yazi { px: 132; b: 284; ortala: true; text: yuz.ram + "%" }

        Yazi { px: 91; b: 323; ortala: true; text: C.t("disk") }
        Yazi { px: 91; b: 340; ortala: true; text: yuz.disk }

        // İşlemci halkası: lsd_rings.lua'daki gösterge, aynı sabitlerle
        // CPU ring: the gauge from lsd_rings.lua, with the same constants
        Canvas {
            id: halka
            readonly property real mx: 50                // merkez (lua x=60) / centre (lua x=60)
            readonly property real my: 265
            readonly property real r: 30                 // graph_radius
            readonly property real kutu: 40              // çizim alanının yarı genişliği / half the canvas box
            readonly property real birim: 3.599          // graph_unit_angle: derece / yüzde · degrees per percent
            readonly property real dilim: 2.7            // graph_unit_thickness: bir dilimin açısı / one tick's angle
            readonly property real yaziR: 20             // txt_radius: değer yazısının yarıçapı / value label radius
            readonly property int deger: Math.max(0, Math.min(100, yuz.cpu))
            // Değer yazısı son dilimin başında durur (lua) / the value label sits at the last tick's start (lua)
            readonly property real yaziAcisi: deger >= 1 ? birim * deger - dilim : 0

            x: (mx - kutu) * yuz.k; y: (my - kutu) * yuz.k
            width: 2 * kutu * yuz.k; height: 2 * kutu * yuz.k
            onDegerChanged: requestPaint()
            onWidthChanged: requestPaint()

            // Açı 0 alttadır, saat yönünde artar (lua angle_to_position, graph_start_angle=180)
            // Angle 0 is at the bottom, growing clockwise (lua angle_to_position, graph_start_angle=180)
            function rad(a) { return (a + 180) * Math.PI / 180 - Math.PI / 2; }

            onPaint: {
                var c = getContext("2d"), k = yuz.k, m = kutu * k;
                var v = yuz.vurgu;
                c.reset();
                c.lineWidth = 3 * k;                     // graph_thickness
                function yay(a, b, renk) {
                    c.beginPath();
                    c.arc(m, m, r * k, rad(a), rad(b), false);
                    c.strokeStyle = renk;
                    c.stroke();
                }
                yay(0, (100 * birim) % 360, Qt.rgba(1, 1, 1, 0.2));                 // graph_bg
                for (var i = 1; i <= deger; i++)
                    yay(birim * i - dilim, birim * i, Qt.rgba(v.r, v.g, v.b, 0.4));   // graph_fg
                yay(birim * deger - 2 * dilim, birim * deger, v);                   // hand_fg
            }
        }
        // lua: x + movex - txt_size/2, y + movey + 3
        Yazi {
            readonly property real a: halka.rad(halka.yaziAcisi)
            boyut: 7
            px: halka.mx + halka.yaziR * Math.cos(a) - boyut / 2
            b: halka.my + halka.yaziR * Math.sin(a) + 3
            text: halka.deger
        }
    }
}
