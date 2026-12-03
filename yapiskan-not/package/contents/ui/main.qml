/*
 * Yapışkan Not / Sticky Note — Plasma 6 masaüstü widget'ı / desktop widget
 * Üst çubuktan sürükle: taşı · Sağ alt köşeden sürükle: boyutlandır
 * Drag the top bar: move · Drag the bottom-right corner: resize
 * Düğmeler / Buttons: renk/color · çoğalt/duplicate · yeni/new · sil/delete
 * Ctrl + fare tekerleği / mouse wheel: yazı boyutu / font size
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support
import "ceviri.js" as C

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    readonly property var renkler: ({
        yellow: { bg: "#fff3a8", bar: "#f7e06e" },
        pink:   { bg: "#ffd1dc", bar: "#f8aabd" },
        green:  { bg: "#d4f5c9", bar: "#ade59a" },
        blue:   { bg: "#cde8ff", bar: "#9fcff7" },
        purple: { bg: "#e6d6ff", bar: "#cbb0fa" },
        orange: { bg: "#ffe0bf", bar: "#fbc48c" },
        white:  { bg: "#fafafa", bar: "#e3e3e3" }
    })
    readonly property var renk: renkler[Plasmoid.configuration.color] || renkler.yellow

    // Widget'ı saran masaüstü kabı (ItemContainer). Panelde ya da başka yerde null kalır.
    property Item kap: null
    function kapBul() {
        var p = root.parent;
        while (p) {
            if (p.layout !== undefined && p.editModeCondition !== undefined && p.layout && p.layout.positionItem) {
                return p;
            }
            p = p.parent;
        }
        return null;
    }
    Component.onCompleted: Qt.callLater(function() {
        kap = kapBul();
        // Basılı tutunca masaüstü düzenleme kipine girmesin (genel düzenleme kipi yine çalışır)
        if (kap) kap.editModeCondition = 1; // ItemContainer.Manual
        dosyaYoksaOlustur();
    })

    // ---- Anlık taşıma ----
    // Masaüstü kabı x/y değişimlerini kısa bir animasyonla (Behavior) uygular; her fare
    // hareketinde animasyon baştan başladığı için not imlecin gerisinde kalır. Bu animasyona
    // QML'den ulaşılamadığından, kaba bir Translate ekleyip farkı her karede telafi ediyoruz:
    // görünen konum = kap.x (animasyonlu) + kayma.x = hedefX  → her zaman tam imlecin altında.
    Translate { id: kayma }
    property real hedefX: 0
    property real hedefY: 0
    property bool telafi: false
    Connections {
        target: root.kap
        enabled: root.telafi
        function onXChanged() { kayma.x = root.hedefX - root.kap.x; }
        function onYChanged() { kayma.y = root.hedefY - root.kap.y; }
    }
    function tasimaBasla() {
        var k = kap;
        bitirAnim.stop();
        bitirZaman.stop();
        var t = [];
        for (var i = 0; i < k.transform.length; i++) if (k.transform[i] !== kayma) t.push(k.transform[i]);
        t.push(kayma);
        k.transform = t;
        hedefX = k.x + kayma.x;
        hedefY = k.y + kayma.y;
        telafi = true;
        k.layout.releaseSpace(k);
    }
    function tasi(x, y) {
        var k = kap;
        hedefX = Math.max(0, Math.min(k.parent.width - k.width, x));
        hedefY = Math.max(0, Math.min(k.parent.height - k.height, y));
        k.x = hedefX;
        k.y = hedefY;
        kayma.x = hedefX - k.x;
        kayma.y = hedefY - k.y;
    }
    function tasimaBitir() {
        kap.layout.positionItem(kap);   // ızgaraya oturt ve konumu kaydet
        bitirZaman.restart();            // kabın animasyonu bitene kadar telafiye devam et
    }
    Timer {
        id: bitirZaman
        interval: Kirigami.Units.longDuration + 50
        onTriggered: { root.telafi = false; bitirAnim.start(); }
    }
    ParallelAnimation {
        id: bitirAnim   // ızgaraya oturtma farkını yumuşakça kapat
        NumberAnimation { target: kayma; property: "x"; to: 0; duration: Kirigami.Units.shortDuration; easing.type: Easing.OutQuad }
        NumberAnimation { target: kayma; property: "y"; to: 0; duration: Kirigami.Units.shortDuration; easing.type: Easing.OutQuad }
    }

    function cogalt(bos) {
        var c = Plasmoid.containment;
        var g = kap ? Qt.rect(kap.x + 32, kap.y + 32, kap.width, kap.height) : Qt.rect(-1, -1, 0, 0);
        var ayar = {
            text: bos ? "" : Plasmoid.configuration.text,
            color: Plasmoid.configuration.color,
            fontSize: Plasmoid.configuration.fontSize,
            notesDir: Plasmoid.configuration.notesDir
        };
        var a = (c && c.createApplet) ? c.createApplet("org.karadag.yapiskan", [], g) : null;
        if (a && a.configuration) {
            for (var k in ayar) a.configuration[k] = ayar[k];
            return;
        }
        // Yedek yol: Plasma betik arayüzü (D-Bus) ile ekle
        if (a) return;
        var js = "var d=desktopById(" + c.id + ");var w=d.addWidget('org.karadag.yapiskan',"
               + [g.x, g.y, g.width, g.height].map(Math.round).join(",") + ");"
               + "w.currentConfigGroup=['General'];";
        for (var k2 in ayar) js += "w.writeConfig(" + JSON.stringify(k2) + "," + JSON.stringify(ayar[k2]) + ");";
        kabuk.connectSource("qdbus org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '"
                            + js.replace(/'/g, "'\\''") + "'");
    }

    P5Support.DataSource {
        id: kabuk
        engine: "executable"
        onNewData: (src, data) => disconnectSource(src)
    }

    // ---- Dosya / Obsidian eşitleme (isteğe bağlı) ----
    // notesDir boşsa not yalnızca widget ayarlarında durur. Doluysa not, o klasörde bir .md
    // dosyasıdır: yazdıkların dosyaya kaydedilir, dosya dışarıdan değişirse (ör. Obsidian) not güncellenir.
    readonly property string notKlasoru: Plasmoid.configuration.notesDir
    readonly property string dosya: notKlasoru !== "" && Plasmoid.configuration.noteFile !== ""
                                    ? notKlasoru + "/" + Plasmoid.configuration.noteFile : ""
    readonly property string betik: decodeURIComponent(Qt.resolvedUrl("../code/not.py").toString().replace("file://", ""))
    property real sonMtime: 0
    property bool kirli: false          // dosyaya yazılmamış yerel değişiklik
    property bool kaydediliyor: false
    property bool tekrarKaydet: false
    property int sayac: 0
    property var isler: ({})

    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'"; }
    function komut(tur, args) {
        sayac++;
        isler[sayac] = tur;
        dosyaIs.connectSource("python3 " + q(betik) + " " + [tur].concat(args).map(q).join(" ") + " # " + sayac);
    }
    function yereldenKaydet(t) {
        if (Plasmoid.configuration.text !== t) Plasmoid.configuration.text = t;
        if (notKlasoru === "" || (t === "" && Plasmoid.configuration.noteFile === "")) { kirli = false; return; }
        if (kaydediliyor) { tekrarKaydet = true; return; }
        kaydediliyor = true;
        komut("save", [notKlasoru, Plasmoid.configuration.noteFile, t, C.t("untitled")]);
    }
    function dosyaYoksaOlustur() {
        if (notKlasoru !== "" && Plasmoid.configuration.noteFile === "" && Plasmoid.configuration.text !== "")
            yereldenKaydet(Plasmoid.configuration.text);
    }
    function sil() {
        if (dosya !== "") komut("trash", [dosya]);   // dosya çöpe, sonra widget kaldırılır
        else Plasmoid.internalAction("remove").trigger();
    }
    Connections {
        target: Plasmoid.configuration
        function onNotesDirChanged() { Plasmoid.configuration.noteFile = ""; root.sonMtime = 0; root.dosyaYoksaOlustur(); }
        function onTextChanged() { if (!root.kirli) root.dosyaYoksaOlustur(); }
    }
    Timer {
        interval: 2000; repeat: true; triggeredOnStart: true
        running: root.dosya !== ""
        onTriggered: if (!root.kirli && !root.kaydediliyor) root.komut("read", [root.dosya])
    }
    P5Support.DataSource {
        id: dosyaIs
        engine: "executable"
        onNewData: (src, data) => {
            disconnectSource(src);
            var m = src.match(/# (\d+)$/), tur = m ? root.isler[m[1]] : "";
            if (m) delete root.isler[m[1]];
            var out = null;
            try { out = JSON.parse(data["stdout"]); } catch (e) {}
            if (data["exit code"] !== 0) console.warn("sticky-note:", tur, data["stderr"]);
            if (tur === "save") {
                root.kaydediliyor = false;
                if (out) {
                    if (Plasmoid.configuration.noteFile !== out.file) Plasmoid.configuration.noteFile = out.file;
                    root.sonMtime = out.mtime;
                }
                if (root.tekrarKaydet) { root.tekrarKaydet = false; root.yereldenKaydet(Plasmoid.configuration.text); }
                else root.kirli = false;
            } else if (tur === "trash") {
                Plasmoid.internalAction("remove").trigger();
            } else if (tur === "read") {
                if (out && out.exists && out.mtime !== root.sonMtime && !root.kirli && !root.kaydediliyor) {
                    root.sonMtime = out.mtime;
                    if (out.text !== Plasmoid.configuration.text) Plasmoid.configuration.text = out.text;
                }
            }
        }
    }

    fullRepresentation: Item {
        id: govde
        Layout.minimumWidth: 140
        Layout.minimumHeight: 110
        Layout.preferredWidth: 260
        Layout.preferredHeight: 260

        property bool silSoruyor: false
        property bool paletAcik: false
        readonly property color yazi: "#2b2b2b"

        HoverHandler { id: uzerinde }

        // gölge
        Rectangle {
            anchors.fill: kagit
            anchors.topMargin: 3; anchors.leftMargin: 2; anchors.rightMargin: -2; anchors.bottomMargin: -4
            radius: kagit.radius
            color: "#000000"; opacity: 0.18
        }

        Rectangle {
            id: kagit
            anchors.fill: parent
            anchors.margins: 4
            radius: 6
            color: root.renk.bg
            clip: true

            // ---- Üst çubuk: sürükleyince taşır ----
            Rectangle {
                id: cubuk
                anchors { left: parent.left; right: parent.right; top: parent.top }
                height: 30
                color: root.renk.bar
                radius: kagit.radius
                Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: parent.radius; color: parent.color }

                MouseArea {
                    id: tasi
                    anchors.fill: parent
                    enabled: root.kap !== null
                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    property point bas
                    property point kapBas
                    onPressed: (fare) => {
                        root.tasimaBasla();
                        bas = mapToItem(root.kap.parent, fare.x, fare.y);
                        kapBas = Qt.point(root.hedefX, root.hedefY);
                    }
                    onPositionChanged: (fare) => {
                        if (!pressed) return;
                        var p = mapToItem(root.kap.parent, fare.x, fare.y);
                        root.tasi(kapBas.x + p.x - bas.x, kapBas.y + p.y - bas.y);
                    }
                    onReleased: root.tasimaBitir()
                    onCanceled: root.tasimaBitir()
                }

                Row {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter; rightMargin: 2 }
                    spacing: 0
                    opacity: uzerinde.hovered || govde.paletAcik || govde.silSoruyor ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 150 } }

                    Repeater {
                        model: govde.paletAcik ? Object.keys(root.renkler) : []
                        Rectangle {
                            width: 18; height: 18; radius: 9
                            anchors.verticalCenter: parent.verticalCenter
                            color: root.renkler[modelData].bar
                            border.width: Plasmoid.configuration.color === modelData ? 2 : 1
                            border.color: "#55000000"
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: { Plasmoid.configuration.color = modelData; govde.paletAcik = false; }
                            }
                        }
                    }
                    Item { width: 4; height: 1; visible: govde.paletAcik }

                    Dugme { ikon: "color-management"; ipucu: C.t("color"); onTiklandi: govde.paletAcik = !govde.paletAcik }
                    Dugme { ikon: "edit-copy"; ipucu: C.t("duplicate"); onTiklandi: root.cogalt(false); visible: !govde.paletAcik }
                    Dugme { ikon: "list-add"; ipucu: C.t("newNote"); onTiklandi: root.cogalt(true); visible: !govde.paletAcik }
                    Dugme {
                        ikon: govde.silSoruyor ? "dialog-ok" : "edit-delete"
                        ipucu: govde.silSoruyor ? C.t("confirmDel") : C.t("del")
                        kirmizi: govde.silSoruyor
                        visible: !govde.paletAcik
                        onTiklandi: {
                            if (govde.silSoruyor) root.sil();
                            else { govde.silSoruyor = true; silZaman.restart(); }
                        }
                    }
                }
                Timer { id: silZaman; interval: 3000; onTriggered: govde.silSoruyor = false }
            }

            // ---- Metin ----
            QQC2.ScrollView {
                anchors { left: parent.left; right: parent.right; top: cubuk.bottom; bottom: parent.bottom }
                anchors.margins: 6
                anchors.bottomMargin: 14

                QQC2.TextArea {
                    id: metin
                    Component.onCompleted: text = Plasmoid.configuration.text
                    wrapMode: TextEdit.Wrap
                    textFormat: TextEdit.PlainText
                    color: govde.yazi
                    selectedTextColor: "#ffffff"
                    selectionColor: "#5a7fd1"
                    placeholderText: C.t("placeholder")
                    placeholderTextColor: "#80000000"
                    font.pixelSize: Plasmoid.configuration.fontSize
                    background: null
                    onTextChanged: if (text !== Plasmoid.configuration.text) { root.kirli = true; kaydet.restart(); }
                    Connections {   // dışarıdan (dosya/Obsidian) gelen değişiklik
                        target: Plasmoid.configuration
                        function onTextChanged() {
                            if (metin.text === Plasmoid.configuration.text) return;
                            var c = metin.cursorPosition;
                            metin.text = Plasmoid.configuration.text;
                            metin.cursorPosition = Math.min(c, metin.length);
                        }
                    }
                    Keys.onPressed: (e) => {
                        if (e.modifiers & Qt.ControlModifier) {
                            if (e.key === Qt.Key_Plus || e.key === Qt.Key_Equal) { boyut(1); e.accepted = true; }
                            else if (e.key === Qt.Key_Minus) { boyut(-1); e.accepted = true; }
                        }
                    }
                    function boyut(d) { Plasmoid.configuration.fontSize = Math.max(8, Math.min(48, Plasmoid.configuration.fontSize + d)); }
                    WheelHandler {
                        acceptedModifiers: Qt.ControlModifier
                        onWheel: (e) => metin.boyut(e.angleDelta.y > 0 ? 1 : -1)
                    }
                }
            }
            Timer {
                id: kaydet; interval: 600
                onTriggered: root.yereldenKaydet(metin.text)
            }

            // ---- Sağ alt köşe: sürükleyince boyutlandırır ----
            Item {
                id: kose
                width: 22; height: 22
                anchors { right: parent.right; bottom: parent.bottom }
                visible: root.kap !== null
                Canvas {
                    anchors.fill: parent
                    opacity: uzerinde.hovered || boyutla.pressed ? 0.55 : 0.2
                    onPaint: {
                        var c = getContext("2d");
                        c.strokeStyle = "#000"; c.lineWidth = 1.5;
                        for (var i = 1; i <= 3; i++) {
                            c.beginPath(); c.moveTo(width - 4 * i - 3, height - 3); c.lineTo(width - 3, height - 4 * i - 3); c.stroke();
                        }
                    }
                }
                MouseArea {
                    id: boyutla
                    anchors.fill: parent
                    anchors.margins: -4
                    cursorShape: Qt.SizeFDiagCursor
                    property point bas
                    property size kapBas
                    onPressed: (fare) => {
                        var k = root.kap;
                        bas = mapToItem(k.parent, fare.x, fare.y);
                        kapBas = Qt.size(k.width, k.height);
                        k.layout.releaseSpace(k);
                    }
                    onPositionChanged: (fare) => {
                        if (!pressed) return;
                        var k = root.kap, p = mapToItem(k.parent, fare.x, fare.y);
                        k.width = Math.max(150, Math.min(k.parent.width - k.x, kapBas.width + p.x - bas.x));
                        k.height = Math.max(120, Math.min(k.parent.height - k.y, kapBas.height + p.y - bas.y));
                    }
                    onReleased: { root.kap.layout.positionItem(root.kap); }
                    onCanceled: released(null)
                }
            }
        }
    }

    component Dugme: Item {
        id: d
        property string ikon
        property string ipucu
        property bool kirmizi: false
        signal tiklandi()
        width: 26; height: 26
        Rectangle {
            anchors.fill: parent; anchors.margins: 2; radius: 4
            color: d.kirmizi ? "#e05555" : "#000000"
            opacity: d.kirmizi ? 0.9 : (ma.containsMouse ? 0.12 : 0)
        }
        Kirigami.Icon {
            anchors.centerIn: parent
            width: 16; height: 16
            source: d.ikon
            color: d.kirmizi ? "#ffffff" : "#333333"
            isMask: true
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: d.tiklandi()
        }
        PC3.ToolTip { text: d.ipucu; visible: ma.containsMouse; delay: 600 }
    }
}
