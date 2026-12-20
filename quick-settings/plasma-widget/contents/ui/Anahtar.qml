/*
 * Windows 11 açma/kapama anahtarı: basılıyken tutamaç uzar, kayarak yer değiştirir.
 * Windows 11 toggle switch: the knob stretches while pressed and slides across.
 */
import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import "yardimci.js" as Y

T.Switch {
    id: a
    hoverEnabled: true
    implicitWidth: 40
    implicitHeight: 20
    padding: 0
    readonly property color vurgu: Kirigami.Theme.highlightColor
    readonly property color metin: Kirigami.Theme.textColor

    indicator: Rectangle {
        width: a.width
        height: a.height
        radius: height / 2
        color: a.checked ? (a.hovered ? Qt.lighter(a.vurgu, 1.08) : a.vurgu)
                         : (a.hovered ? Y.saydam(a.metin, 0.08) : "transparent")
        border.width: a.checked ? 0 : 1
        border.color: Y.saydam(a.metin, 0.62)
        Behavior on color { ColorAnimation { duration: 150 } }

        Rectangle {
            readonly property real boy: a.pressed ? 14 : a.hovered ? 14 : 12
            width: a.pressed ? boy + 3 : boy
            height: boy
            radius: boy / 2
            y: (parent.height - height) / 2
            x: a.checked ? parent.width - width - (parent.height - boy) / 2 : (parent.height - boy) / 2
            color: a.checked ? Kirigami.Theme.highlightedTextColor : Y.saydam(a.metin, 0.8)
            Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            Behavior on height { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        }
    }
}
