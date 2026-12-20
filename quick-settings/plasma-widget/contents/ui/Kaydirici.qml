/*
 * Windows 11 kaydırıcısı: ince iz, vurgu dolgusu, üzerine gelince büyüyen / basınca küçülen tutamaç
 * noktası, sürüklerken değer baloncuğu, fare tekerleği.
 * Windows 11 slider: thin track, accent fill, a thumb dot that grows on hover and shrinks on press,
 * a value bubble while dragging, mouse-wheel steps.
 */
import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import "yardimci.js" as Y

T.Slider {
    id: k
    from: 0
    to: 100
    stepSize: 1
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    implicitWidth: 200
    implicitHeight: 32
    leftPadding: 10
    rightPadding: 10
    property int tekerlekAdimi: 2
    // Dış değer: sürüklenmiyorken kaydırıcıya uygulanır; kullanıcı değişikliği degerSecildi ile gelir.
    // value'ya hiç atama yapılmaz, böylece dış bağlama kopmaz.
    // External value: applied while not dragging; user changes arrive through degerSecildi.
    // Nothing assigns to value, so the external binding never breaks.
    property real deger: 0
    signal degerSecildi(real v)

    Binding on value {
        value: k.deger
        when: !k.pressed
        restoreMode: Binding.RestoreNone
    }
    onMoved: degerSecildi(value)

    readonly property color vurgu: Kirigami.Theme.highlightColor
    readonly property color metin: Kirigami.Theme.textColor

    background: Item {
        x: k.leftPadding
        y: k.topPadding + k.availableHeight / 2 - height / 2
        width: k.availableWidth
        height: 4
        Rectangle {
            anchors.fill: parent
            radius: 2
            color: Y.saydam(k.metin, 0.32)
        }
        Rectangle {
            width: k.visualPosition * parent.width
            height: parent.height
            radius: 2
            color: k.enabled ? k.vurgu : Y.saydam(k.metin, 0.5)
        }
    }

    handle: Rectangle {
        x: k.leftPadding + k.visualPosition * k.availableWidth - width / 2
        y: k.topPadding + k.availableHeight / 2 - height / 2
        width: 20
        height: 20
        radius: 10
        color: Qt.tint(Kirigami.Theme.backgroundColor, Y.saydam(k.metin, 0.08))
        border.width: 1
        border.color: Y.saydam(k.metin, 0.14)

        Rectangle {
            anchors.centerIn: parent
            width: k.pressed ? 10 : k.hovered ? 14 : 12
            height: width
            radius: width / 2
            color: k.enabled ? k.vurgu : Y.saydam(k.metin, 0.5)
            Behavior on width { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        }

        // Değer baloncuğu / value bubble
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.top
            anchors.bottomMargin: 8
            width: baloncukMetni.implicitWidth + 16
            height: 28
            radius: 4
            color: Qt.tint(Kirigami.Theme.backgroundColor, Y.saydam(k.metin, 0.06))
            border.width: 1
            border.color: Y.saydam(k.metin, 0.12)
            opacity: k.pressed ? 1 : 0
            visible: opacity > 0
            scale: k.pressed ? 1 : 0.9
            Behavior on opacity { NumberAnimation { duration: 120 } }
            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            Text {
                id: baloncukMetni
                anchors.centerIn: parent
                text: Math.round(k.value)
                color: k.metin
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }
        }
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: olay => {
            const yon = (olay.angleDelta.y || -olay.angleDelta.x) > 0 ? 1 : -1;
            k.degerSecildi(Math.max(k.from, Math.min(k.to, k.deger + yon * k.tekerlekAdimi)));
        }
    }
}
