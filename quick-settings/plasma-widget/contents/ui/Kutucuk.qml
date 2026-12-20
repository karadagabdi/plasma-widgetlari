/*
 * Hızlı ayar kutucuğu (Windows 11): açıkken vurgu renginde. "bolunmus" ise sağda ayrıntı oku
 * vardır (Wi-Fi, Bluetooth). Etiket kutunun altında.
 * Quick settings tile (Windows 11): accent-filled when on. A split tile has a chevron on the right
 * that opens a detail page (Wi-Fi, Bluetooth). The label sits under the tile.
 */
import QtQuick
import org.kde.kirigami as Kirigami
import "yardimci.js" as Y

Item {
    id: k
    property string simge: ""
    property int wifiSinyal: -1         // ≥0 ise simge yerine çizilmiş Wi-Fi / draws the Wi-Fi fan instead
    property bool wifiKapali: false
    property string etiket: ""
    property bool acik: false
    property bool bolunmus: false
    property bool mesgul: false         // geçiş sürüyor / a change is in progress
    signal degistir()
    signal ayrinti()

    implicitWidth: 100
    implicitHeight: kutu.height + 6 + etiketMetni.implicitHeight
    activeFocusOnTab: true
    Accessible.role: Accessible.CheckBox
    Accessible.name: etiket
    Accessible.checked: acik
    Keys.onSpacePressed: degistir()
    Keys.onReturnPressed: bolunmus ? ayrinti() : degistir()
    Keys.onRightPressed: if (bolunmus) ayrinti()

    readonly property color vurgu: Kirigami.Theme.highlightColor
    readonly property color metin: Kirigami.Theme.textColor
    readonly property color simgeRengi: acik ? Kirigami.Theme.highlightedTextColor : metin
    readonly property real okGenisligi: bolunmus ? 34 : 0

    Rectangle {
        id: kutu
        width: parent.width
        height: 48
        radius: 6
        color: k.acik ? k.vurgu : Y.saydam(k.metin, 0.07)
        border.width: k.acik ? 0 : 1
        border.color: Y.saydam(k.metin, 0.09)
        Behavior on color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
        scale: anaFare.pressed || okFare.pressed ? 0.97 : 1
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

        // Sol (aç/kapa) bölümün üzerine gelme katmanı: sol köşeler yuvarlak, sağ düz
        // Hover layer of the toggle part: rounded on the left, square on the right
        Item {
            width: parent.width - k.okGenisligi
            height: parent.height
            clip: true
            Rectangle {
                width: parent.width + (k.bolunmus ? 8 : 0)
                height: parent.height
                radius: 6
                color: anaFare.pressed ? Qt.rgba(0, 0, 0, 0.08)
                     : anaFare.containsMouse ? Y.saydam(k.acik ? "#ffffff" : k.metin, 0.08) : "transparent"
                Behavior on color { ColorAnimation { duration: 100 } }
            }
        }
        Item {
            visible: k.bolunmus
            x: parent.width - k.okGenisligi
            width: k.okGenisligi
            height: parent.height
            clip: true
            Rectangle {
                x: -8
                width: parent.width + 8
                height: parent.height
                radius: 6
                color: okFare.pressed ? Qt.rgba(0, 0, 0, 0.08)
                     : okFare.containsMouse ? Y.saydam(k.acik ? "#ffffff" : k.metin, 0.08) : "transparent"
                Behavior on color { ColorAnimation { duration: 100 } }
            }
        }

        // Simge / icon
        Item {
            width: parent.width - k.okGenisligi
            height: parent.height
            Kirigami.Icon {
                anchors.centerIn: parent
                visible: k.wifiSinyal < 0
                source: k.simge
                width: 22; height: 22
                isMask: true
                color: k.simgeRengi
            }
            SinyalSimgesi {
                anchors.centerIn: parent
                visible: k.wifiSinyal >= 0
                width: 22; height: 22
                sinyal: k.wifiSinyal
                kapali: k.wifiKapali
                renk: k.simgeRengi
            }
        }

        // Ayırıcı ve ok / divider and chevron
        Rectangle {
            visible: k.bolunmus
            x: parent.width - k.okGenisligi
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: parent.height - 20
            color: Y.saydam(k.simgeRengi, 0.25)
        }
        Kirigami.Icon {
            visible: k.bolunmus
            x: parent.width - k.okGenisligi + (k.okGenisligi - width) / 2
            anchors.verticalCenter: parent.verticalCenter
            source: "go-next-symbolic"
            width: 16; height: 16
            isMask: true
            color: k.simgeRengi
        }

        MouseArea {
            id: anaFare
            width: parent.width - k.okGenisligi
            height: parent.height
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: k.degistir()
        }
        MouseArea {
            id: okFare
            visible: k.bolunmus
            x: parent.width - k.okGenisligi
            width: k.okGenisligi
            height: parent.height
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: k.ayrinti()
        }

        // Odak halkası / focus ring
        Rectangle {
            anchors.fill: parent
            anchors.margins: -3
            radius: 8
            color: "transparent"
            border.width: 2
            border.color: k.metin
            visible: k.activeFocus
        }
    }

    Text {
        id: etiketMetni
        anchors.top: kutu.bottom
        anchors.topMargin: 6
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: k.etiket
        elide: Text.ElideRight
        color: k.metin
        font.pointSize: Kirigami.Theme.smallFont.pointSize
    }
}
