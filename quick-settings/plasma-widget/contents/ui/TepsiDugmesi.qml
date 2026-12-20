/*
 * Paneldeki düğme (Windows 11 görev çubuğu): Wi-Fi, ses ve pil simgeleri tek yuvarlak düğmede.
 * Tıkla: panel; orta tık: sessiz; tekerlek: ses.
 * The panel button (Windows 11 taskbar): Wi-Fi, volume and battery icons in one rounded button.
 * Click: panel; middle click: mute; wheel: volume.
 */
import QtQuick
import org.kde.kirigami as Kirigami
import "yardimci.js" as Y

Item {
    id: d
    required property QtObject arka
    property bool acik: false
    // Basış anındaki açıklık: açıkken basınca Plasma paneli tıklamadan önce kapatır (Dijital Saat'teki wasExpanded)
    // Open state at press: while open, a press makes Plasma close the popup before the click (wasExpanded)
    signal tiklandi(bool oncedenAcik)

    readonly property real simge: Math.max(16, Math.min(22, height - 6))
    readonly property color renk: Kirigami.Theme.textColor

    implicitWidth: satir.implicitWidth + 18
    implicitHeight: 24

    Rectangle {
        anchors.centerIn: parent
        width: satir.implicitWidth + 14
        height: Math.min(parent.height - 2, d.simge + 6)
        radius: 4
        color: fare.pressed ? Y.saydam(d.renk, 0.06)
             : d.acik ? Y.saydam(d.renk, 0.12)
             : fare.containsMouse ? Y.saydam(d.renk, 0.09) : "transparent"
        border.width: d.acik || fare.containsMouse ? 1 : 0
        border.color: Y.saydam(d.renk, 0.06)
        Behavior on color { ColorAnimation { duration: 120 } }
    }

    Row {
        id: satir
        anchors.centerIn: parent
        spacing: 10
        scale: fare.pressed ? 0.94 : 1
        Behavior on scale { NumberAnimation { duration: 100 } }

        // Ağ: uçak / kablolu / Wi-Fi / network: airplane / wired / Wi-Fi
        Item {
            width: d.simge; height: d.simge
            Kirigami.Icon {
                anchors.fill: parent
                visible: d.arka.ucak || (d.arka.kablolu && !d.arka.wifiAdi)
                source: d.arka.ucak ? "airplane-mode-symbolic" : "network-wired-symbolic"
                isMask: true
                color: d.renk
            }
            SinyalSimgesi {
                anchors.fill: parent
                visible: !d.arka.ucak && !(d.arka.kablolu && !d.arka.wifiAdi)
                sinyal: d.arka.wifiAdi ? d.arka.wifiSinyal : 0
                kapali: !d.arka.wifiAcik
                renk: d.renk
            }
        }
        HoparlorSimgesi {
            width: d.simge; height: d.simge
            ses: d.arka.ses
            sessiz: d.arka.sessiz || !d.arka.sesVar
            renk: d.renk
        }
        PilSimgesi {
            visible: d.arka.pilVar
            width: d.simge; height: d.simge
            yuzde: d.arka.pilYuzde
            sarj: d.arka.pilSarj
            renk: d.renk
        }
    }

    MouseArea {
        id: fare
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        property bool acikti: false
        onPressed: acikti = d.acik
        onClicked: olay => {
            if (olay.button === Qt.MiddleButton) d.arka.sessizDegistir();
            else d.tiklandi(acikti);
        }
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: olay => {
            const yon = (olay.angleDelta.y || -olay.angleDelta.x) > 0 ? 1 : -1;
            d.arka.sesAyarla(Math.max(0, Math.min(100, d.arka.ses + yon * 2)));
        }
    }
}
