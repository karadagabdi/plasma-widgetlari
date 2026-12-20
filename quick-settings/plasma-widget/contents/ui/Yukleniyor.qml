/*
 * Windows 11 tarzı dönen halka: yay hem döner hem uzayıp kısalır.
 * Windows 11 style progress ring: the arc spins while it grows and shrinks.
 */
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

Item {
    id: y
    property color renk: Kirigami.Theme.highlightColor
    property bool calisiyor: visible
    implicitWidth: 16
    implicitHeight: 16

    Shape {
        id: halka
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        property real yay: 40
        ShapePath {
            strokeColor: y.renk
            strokeWidth: Math.max(1.5, y.width / 9)
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: y.width / 2; centerY: y.height / 2
                radiusX: y.width / 2 - 1.5; radiusY: y.height / 2 - 1.5
                startAngle: -90; sweepAngle: halka.yay
            }
        }
        RotationAnimator on rotation {
            running: y.calisiyor
            from: 0; to: 360
            duration: 1100
            loops: Animation.Infinite
        }
        SequentialAnimation on yay {
            running: y.calisiyor
            loops: Animation.Infinite
            NumberAnimation { from: 40; to: 260; duration: 900; easing.type: Easing.InOutCubic }
            NumberAnimation { from: 260; to: 40; duration: 900; easing.type: Easing.InOutCubic }
        }
    }
}
