/*
 * Alışkanlık Takibi / Habit Tracker — Plasma 6 widget
 * Alışkanlıklar bir klasördeki Markdown notlarıdır (Obsidian Habit Tracker 21 biçimi).
 * Habits are Markdown notes in a folder (Obsidian Habit Tracker 21 format).
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC3
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami
import "ceviri.js" as C

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation

    // Ayarlar (contents/config/main.xml). Boş klasör = widget'ın kendi klasörü.
    readonly property string habitDir: Plasmoid.configuration.habitDir
    readonly property color renk: Plasmoid.configuration.color
    readonly property int gunSayisi: Plasmoid.configuration.dayCount
    readonly property var baslangic: tarihCoz(Plasmoid.configuration.startDate)
    readonly property string tablo: Plasmoid.configuration.obsidianTable

    property var habits: []
    property var done: ({})
    property int pending: 0
    property int sayac: 0
    property bool yuklendi: false
    property bool klasorHata: false
    property string bugun: iso(new Date())

    // düzenleme durumu
    property bool duzenle: false
    property string silinecek: ""
    property string adlandirilan: ""
    onDuzenleChanged: { silinecek = ""; adlandirilan = ""; }

    readonly property string script: decodeURIComponent(Qt.resolvedUrl("../code/ht.py").toString().replace("file://", ""))
    readonly property var tarihler: {
        var a = [];
        for (var i = 0; i < gunSayisi; i++)
            a.push(new Date(baslangic.getFullYear(), baslangic.getMonth(), baslangic.getDate() + i));
        return a;
    }
    readonly property string baslik: C.aralik(tarihler[0], tarihler[tarihler.length - 1])

    function iso(d) {
        function p(n) { return n < 10 ? "0" + n : "" + n; }
        return d.getFullYear() + "-" + p(d.getMonth() + 1) + "-" + p(d.getDate());
    }
    function haftaBasi() {
        var t = new Date(), g = (t.getDay() + 6) % 7;   // Pazartesi / Monday
        return new Date(t.getFullYear(), t.getMonth(), t.getDate() - g);
    }
    function tarihCoz(s) {
        var p = String(s).split("-");
        var d = new Date(+p[0], +p[1] - 1, +p[2]);
        return (p.length === 3 && !isNaN(d.getTime())) ? d : haftaBasi();
    }
    function kaydir(gun) {
        Plasmoid.configuration.startDate = iso(new Date(baslangic.getFullYear(), baslangic.getMonth(), baslangic.getDate() + gun));
    }
    function buHafta() { Plasmoid.configuration.startDate = iso(haftaBasi()); }
    function sutun(n) { Plasmoid.configuration.dayCount = Math.max(1, Math.min(31, gunSayisi + n)); }

    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'"; }
    function calistir(args) {
        pending++;
        sayac++;
        exec.connectSource("python3 " + q(script) + " " + args.map(q).join(" ") + " # " + sayac);
    }
    function yenile() { if (pending === 0) exec.connectSource("python3 " + q(script) + " list " + q(habitDir)); }
    function degistir(file, date) {
        var k = file + "|" + date, d = Object.assign({}, done);
        if (d[k]) delete d[k]; else d[k] = true;
        done = d;
        calistir(["toggle", file, date]);
    }
    function ekle(ad) { if (ad.trim().length) calistir(["add", habitDir, ad.trim()]); }
    function adlandir(file, ad) { if (ad.trim().length) calistir(["rename", file, ad.trim()]); adlandirilan = ""; }
    // Bağlı Obsidian tablosunu widget'ın tarih aralığına getir / keep the linked Obsidian table in step
    function aynala() {
        if (tablo === "") return;
        calistir(["mirror", tablo, habitDir, iso(tarihler[0]), iso(tarihler[tarihler.length - 1]),
                  String(Plasmoid.configuration.color), baslik]);
    }
    onTarihlerChanged: aynaZaman.restart()
    Timer { id: aynaZaman; interval: 400; onTriggered: root.aynala() }
    Component.onCompleted: aynaZaman.restart()

    function sil(file) {
        if (silinecek === file) { calistir(["delete", file]); silinecek = ""; }
        else silinecek = file;
    }

    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: (src, data) => {
            disconnectSource(src);
            if (src.indexOf(" list ") < 0) {
                if (data["exit code"] !== 0) console.warn("habit-tracker:", src, data["stderr"]);
                root.pending = Math.max(0, root.pending - 1);
                root.yenile();
                return;
            }
            if (root.pending > 0) return;
            root.klasorHata = data["exit code"] !== 0;
            if (root.klasorHata) return;
            try {
                var list = JSON.parse(data["stdout"]), d = {};
                list.forEach(h => h.entries.forEach(e => d[h.file + "|" + e] = true));
                root.habits = list;
                root.done = d;
                root.yuklendi = true;
            } catch (e) { console.warn("habit-tracker:", e, data["stderr"]); }
        }
    }

    Timer {
        interval: 5000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: { root.bugun = root.iso(new Date()); root.yenile(); }
    }
    Connections {
        target: Plasmoid.configuration
        function onHabitDirChanged() { root.habits = []; root.done = {}; root.yuklendi = false; root.yenile(); aynaZaman.restart(); }
        function onObsidianTableChanged() { aynaZaman.restart(); }
        function onColorChanged() { aynaZaman.restart(); }
    }

    fullRepresentation: Item {
        id: govde
        Layout.minimumWidth: Kirigami.Units.gridUnit * 16
        Layout.minimumHeight: Kirigami.Units.gridUnit * 14
        Layout.preferredWidth: 420
        Layout.preferredHeight: 500

        readonly property color yazi: Kirigami.Theme.textColor
        function soluk(a) { return Qt.rgba(yazi.r, yazi.g, yazi.b, a); }

        readonly property real isimW: Math.min(150, width * 0.32)
        readonly property real ekW: root.duzenle ? 64 : 0          // sağdaki düzenleme sütunu
        readonly property real ekH: root.duzenle ? 44 : 0          // alttaki "yeni alışkanlık" satırı
        readonly property real hucre: Math.max(16, Math.min(
            (width - isimW - ekW - 8) / root.gunSayisi,
            (height - ust.height - ekH - 16) / (Math.max(1, root.habits.length) + 1)))

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 4
            spacing: 6
            visible: !root.klasorHata

            // ---- Başlık satırı ----
            RowLayout {
                id: ust
                Layout.fillWidth: true
                spacing: 2
                PC3.Label {
                    text: root.baslik
                    font.bold: true
                    font.pixelSize: 20
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                PC3.ToolButton {
                    visible: root.duzenle; icon.name: "go-previous"
                    onClicked: root.kaydir(-root.gunSayisi)
                    PC3.ToolTip.text: C.t("prevPeriod"); PC3.ToolTip.visible: hovered
                }
                PC3.ToolButton {
                    visible: root.duzenle; icon.name: "go-jump-today"
                    onClicked: root.buHafta()
                    PC3.ToolTip.text: C.t("thisWeek"); PC3.ToolTip.visible: hovered
                }
                PC3.ToolButton {
                    visible: root.duzenle; icon.name: "go-next"
                    onClicked: root.kaydir(root.gunSayisi)
                    PC3.ToolTip.text: C.t("nextPeriod"); PC3.ToolTip.visible: hovered
                }
                PC3.ToolButton {
                    icon.name: root.duzenle ? "dialog-ok-apply" : "document-edit"
                    checkable: true
                    checked: root.duzenle
                    opacity: root.duzenle || hovered ? 1 : 0.45
                    onToggled: root.duzenle = checked
                    PC3.ToolTip.text: root.duzenle ? C.t("doneEditing") : C.t("edit"); PC3.ToolTip.visible: hovered
                }
            }

            Column {
                spacing: 0

                // ---- Gün başlıkları ----
                Row {
                    Item { width: isimW; height: hucre }
                    Repeater {
                        model: root.tarihler
                        Column {
                            width: hucre; height: hucre
                            readonly property bool bugunMu: root.iso(modelData) === root.bugun
                            PC3.Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: C.gunKisa(modelData)
                                font.pixelSize: Math.max(9, hucre * 0.26)
                                opacity: parent.bugunMu ? 1 : 0.7
                                color: parent.bugunMu ? Kirigami.Theme.highlightColor : Kirigami.Theme.textColor
                            }
                            PC3.Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.getDate()
                                font.pixelSize: Math.max(11, hucre * 0.34)
                                font.bold: true
                                color: parent.bugunMu ? Kirigami.Theme.highlightColor : Kirigami.Theme.textColor
                            }
                        }
                    }
                    // sütun ekle / çıkar
                    Row {
                        visible: root.duzenle
                        width: ekW; height: hucre
                        PC3.ToolButton {
                            width: 32; height: Math.min(32, hucre); anchors.verticalCenter: parent.verticalCenter
                            icon.name: "list-remove"; enabled: root.gunSayisi > 1
                            onClicked: root.sutun(-1)
                            PC3.ToolTip.text: C.t("removeDay"); PC3.ToolTip.visible: hovered
                        }
                        PC3.ToolButton {
                            width: 32; height: Math.min(32, hucre); anchors.verticalCenter: parent.verticalCenter
                            icon.name: "list-add"; enabled: root.gunSayisi < 31
                            onClicked: root.sutun(1)
                            PC3.ToolTip.text: C.t("addDay"); PC3.ToolTip.visible: hovered
                        }
                    }
                }

                // ---- Alışkanlık satırları ----
                Repeater {
                    model: root.habits
                    Row {
                        property var h: modelData
                        Item {
                            width: isimW; height: hucre
                            PC3.Label {
                                anchors.fill: parent
                                visible: root.adlandirilan !== h.file
                                text: h.title
                                elide: Text.ElideRight
                                verticalAlignment: Text.AlignVCenter
                                font.pixelSize: Math.max(12, hucre * 0.36)
                                font.underline: root.duzenle && adMa.containsMouse
                                MouseArea {
                                    id: adMa
                                    anchors.fill: parent
                                    enabled: root.duzenle
                                    hoverEnabled: true
                                    cursorShape: root.duzenle ? Qt.IBeamCursor : Qt.ArrowCursor
                                    onClicked: root.adlandirilan = h.file
                                }
                            }
                            PC3.TextField {
                                anchors.fill: parent
                                anchors.rightMargin: 4
                                visible: root.adlandirilan === h.file
                                text: h.title
                                onVisibleChanged: if (visible) { forceActiveFocus(); selectAll(); }
                                onAccepted: root.adlandir(h.file, text)
                                Keys.onEscapePressed: root.adlandirilan = ""
                            }
                        }
                        Repeater {
                            model: root.tarihler
                            Item {
                                width: hucre; height: hucre
                                readonly property string tarih: root.iso(modelData)
                                readonly property bool isaretli: !!root.done[h.file + "|" + tarih]
                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: Math.max(2, hucre * 0.1)
                                    radius: width * 0.22
                                    color: parent.isaretli ? root.renk : govde.soluk(ma.containsMouse ? 0.18 : 0.07)
                                    border.width: parent.tarih === root.bugun ? 2 : 1
                                    border.color: parent.tarih === root.bugun ? Kirigami.Theme.highlightColor : govde.soluk(0.15)
                                    Behavior on color { ColorAnimation { duration: 120 } }
                                    Kirigami.Icon {
                                        anchors.centerIn: parent
                                        width: parent.width * 0.6; height: width
                                        source: "checkmark"
                                        color: "white"
                                        isMask: true
                                        visible: parent.parent.isaretli
                                    }
                                }
                                MouseArea {
                                    id: ma
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.degistir(h.file, parent.tarih)
                                }
                            }
                        }
                        // satır sil (iki tık: önce onay sorar)
                        Item {
                            visible: root.duzenle
                            width: ekW; height: hucre
                            PC3.ToolButton {
                                anchors.centerIn: parent
                                height: Math.min(32, hucre)
                                readonly property bool soruyor: root.silinecek === h.file
                                icon.name: soruyor ? "" : "edit-delete"
                                text: soruyor ? C.t("sure") : ""
                                display: soruyor ? QQC2.AbstractButton.TextOnly : QQC2.AbstractButton.IconOnly
                                palette.buttonText: soruyor ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
                                onClicked: root.sil(h.file)
                                PC3.ToolTip.text: soruyor ? C.t("confirmDel") : C.t("deleteHabit")
                                PC3.ToolTip.visible: hovered
                            }
                        }
                    }
                }

                // ---- Yeni alışkanlık (satır ekle) ----
                RowLayout {
                    visible: root.duzenle
                    width: isimW + hucre * root.gunSayisi + ekW
                    height: ekH
                    PC3.TextField {
                        id: yeniAd
                        Layout.fillWidth: true
                        placeholderText: C.t("newHabit")
                        onAccepted: { root.ekle(text); text = ""; }
                        Keys.onEscapePressed: text = ""
                    }
                    PC3.ToolButton {
                        icon.name: "list-add"
                        text: C.t("addRow")
                        enabled: yeniAd.text.trim().length > 0
                        onClicked: { root.ekle(yeniAd.text); yeniAd.text = ""; }
                    }
                }
            }
            Item { Layout.fillHeight: true }
        }

        // Henüz alışkanlık yok
        Kirigami.PlaceholderMessage {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: Kirigami.Units.gridUnit
            width: parent.width - Kirigami.Units.gridUnit * 2
            visible: root.yuklendi && !root.klasorHata && root.habits.length === 0 && !root.duzenle
            icon.name: "view-calendar-tasks"
            text: C.t("noHabits")
            explanation: C.t("noHabitsHelp")
        }

        // Klasör okunamıyorsa
        Kirigami.PlaceholderMessage {
            anchors.centerIn: parent
            width: parent.width - Kirigami.Units.gridUnit * 2
            visible: root.klasorHata
            icon.name: "folder-open"
            text: C.t("cantRead")
            explanation: C.t("cantReadHelp")
            helpfulAction: QQC2.Action {
                icon.name: "configure"
                text: C.t("configure")
                onTriggered: Plasmoid.internalAction("configure").trigger()
            }
        }
    }
}
