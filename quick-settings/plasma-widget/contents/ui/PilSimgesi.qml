/*
 * Windows 11 tarzı yatay pil: doluluk dolgusu, şarjda şimşek, %10 altında kırmızı.
 * Windows 11 style horizontal battery: fill level, a bolt while charging, red below 10%.
 */
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

Item {
    id: s
    property int yuzde: 100
    property bool sarj: false
    property color renk: Kirigami.Theme.textColor
    implicitWidth: 16
    implicitHeight: 16

    readonly property real b: width / 16
    readonly property bool dusuk: !sarj && yuzde <= 10
    readonly property color dolguRengi: dusuk ? Kirigami.Theme.negativeTextColor : renk

    Rectangle {   // gövde / body
        id: govde
        x: 0.6 * s.b; y: 4.4 * s.b
        width: 13 * s.b; height: 7.2 * s.b
        radius: 1.0 * s.b
        color: "transparent"
        border.color: s.renk
        border.width: 1.0 * s.b
        Rectangle {   // dolgu / fill
            x: 2 * s.b; y: 2 * s.b
            height: parent.height - 4 * s.b
            width: Math.max(0.8 * s.b, (parent.width - 4 * s.b) * Math.min(100, s.yuzde) / 100)
            radius: 0.25 * s.b
            color: s.dolguRengi
            Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutQuart } }
        }
    }
    Rectangle {   // uç / nub
        x: govde.x + govde.width + 0.4 * s.b
        y: 6.6 * s.b
        width: 1.3 * s.b; height: 2.8 * s.b
        radius: 0.25 * s.b
        color: s.renk
    }
    Shape {   // şimşek / bolt
        visible: s.sarj
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: Kirigami.Theme.backgroundColor
            strokeColor: s.renk
            strokeWidth: 0.8 * s.b
            joinStyle: ShapePath.MiterJoin
            startX: 8.4 * s.b; startY: 2.2 * s.b
            PathLine { x: 4.4 * s.b; y: 8.6 * s.b }
            PathLine { x: 7.2 * s.b; y: 8.6 * s.b }
            PathLine { x: 6.2 * s.b; y: 13.8 * s.b }
            PathLine { x: 10.4 * s.b; y: 7.2 * s.b }
            PathLine { x: 7.6 * s.b; y: 7.2 * s.b }
            PathLine { x: 8.4 * s.b; y: 2.2 * s.b }
        }
    }
}
