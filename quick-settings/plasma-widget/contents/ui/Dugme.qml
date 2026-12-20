/*
 * Windows 11 düğmesi / button. tur: "vurgulu" (accent), "normal" (subtle fill), "duz" (flat link-like).
 * Yalnız simge verilirse kare simge düğmesi olur / with only an icon it becomes a square icon button.
 */
import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import "yardimci.js" as Y

T.Button {
    id: d
    property string tur: "normal"
    property string simge: ""
    property real simgeBoyu: 18
    property alias ipucu: ipucuMetni.text
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus

    // Metinsiz düğme kare olur; simge yerine çocuk öğe de konabilir (ör. HoparlorSimgesi)
    // A button without text is square; a child item can stand in for the icon (e.g. HoparlorSimgesi)
    readonly property bool yalnizSimge: text === ""
    readonly property color vurgu: Kirigami.Theme.highlightColor
    readonly property color metin: Kirigami.Theme.textColor
    readonly property color yaziRengi: !enabled ? Y.saydam(metin, 0.4)
                                      : tur === "vurgulu" ? Kirigami.Theme.highlightedTextColor
                                      : tur === "duz" && !yalnizSimge ? (hovered ? Qt.lighter(vurgu, 1.15) : vurgu)
                                      : metin

    implicitHeight: 32
    // Düz metin düğmesi bağlantı gibi dar, diğerleri en az 96 / flat text buttons hug their text, others ≥ 96
    implicitWidth: yalnizSimge ? 32 : Math.max(tur === "duz" ? 0 : 96, etiket.implicitWidth + leftPadding + rightPadding)
    leftPadding: yalnizSimge ? 0 : 12
    rightPadding: leftPadding

    background: Rectangle {
        radius: 4
        visible: d.tur !== "duz" || d.yalnizSimge
        color: {
            if (d.tur === "vurgulu")
                return !d.enabled ? Y.saydam(d.metin, 0.16) : d.down ? Qt.darker(d.vurgu, 1.12) : d.hovered ? Qt.lighter(d.vurgu, 1.08) : d.vurgu;
            if (d.tur === "duz")
                return d.down ? Y.saydam(d.metin, 0.04) : d.hovered ? Y.saydam(d.metin, 0.08) : "transparent";
            return d.down ? Y.saydam(d.metin, 0.04) : d.hovered ? Y.saydam(d.metin, 0.1) : Y.saydam(d.metin, 0.06);
        }
        border.width: d.tur === "normal" ? 1 : 0
        border.color: Y.saydam(d.metin, 0.08)
        Behavior on color { ColorAnimation { duration: 100 } }
        // Klavye odağı / keyboard focus ring
        Rectangle {
            anchors.fill: parent
            anchors.margins: -2
            radius: 6
            color: "transparent"
            border.width: 2
            border.color: d.metin
            visible: d.visualFocus
        }
    }

    contentItem: Item {
        implicitWidth: d.yalnizSimge ? d.simgeBoyu : etiket.implicitWidth
        implicitHeight: 20
        Kirigami.Icon {
            anchors.centerIn: parent
            visible: d.simge !== ""
            source: d.simge
            width: d.simgeBoyu
            height: d.simgeBoyu
            isMask: true
            color: d.yaziRengi
            scale: d.down ? 0.88 : 1
            Behavior on scale { NumberAnimation { duration: 100 } }
        }
        Text {
            id: etiket
            anchors.centerIn: parent
            text: d.text
            visible: d.text !== ""
            color: d.yaziRengi
            font: Kirigami.Theme.defaultFont
            elide: Text.ElideRight
            width: Math.min(implicitWidth, parent.width)
        }
    }

    // Basit ipucu: üstte, 600 ms sonra / a plain tooltip above, after 600 ms
    Rectangle {
        id: ipucu
        visible: opacity > 0
        opacity: ipucuMetni.text !== "" && d.hovered && ipucuSayac.doldu ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
        z: 100
        anchors.bottom: parent.top
        anchors.bottomMargin: 6
        anchors.horizontalCenter: parent.horizontalCenter
        width: ipucuMetni.implicitWidth + 14
        height: ipucuMetni.implicitHeight + 8
        radius: 4
        color: Qt.tint(Kirigami.Theme.backgroundColor, Y.saydam(d.metin, 0.06))
        border.width: 1
        border.color: Y.saydam(d.metin, 0.12)
        Text {
            id: ipucuMetni
            anchors.centerIn: parent
            color: d.metin
            font.pointSize: Kirigami.Theme.smallFont.pointSize
        }
        Timer {
            id: ipucuSayac
            property bool doldu: false
            interval: 600
            running: d.hovered
            onRunningChanged: if (!running) doldu = false
            onTriggered: doldu = true
        }
    }
}
