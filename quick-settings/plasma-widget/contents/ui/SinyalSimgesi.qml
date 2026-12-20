/*
 * Windows 11 tarzı Wi-Fi yelpazesi: dolu çubuklar tam renk, kalanlar soluk; isteğe bağlı kilit.
 * Windows 11 style Wi-Fi fan: filled bars at full colour, the rest faded; optional lock.
 * Vektör çizilir, her ölçekte keskindir / drawn as vectors, sharp at any scale.
 */
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import "yardimci.js" as Y

Item {
    id: s
    property int sinyal: 0          // 0-100
    property bool kilit: false
    property bool kapali: false     // Wi-Fi kapalı: hepsi soluk + çizgi / off: all faded + slash
    property color renk: Kirigami.Theme.textColor
    implicitWidth: 16
    implicitHeight: 16

    readonly property int seviye: kapali ? 0 : Y.seviye(sinyal)
    readonly property color soluk: Y.saydam(renk, 0.3)
    readonly property real b: width / 16          // ölçek / scale
    readonly property real mx: width / 2
    readonly property real my: height * 0.84
    readonly property real kalinlik: 1.6 * b

    function cubukRengi(n) { return seviye >= n ? renk : soluk; }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        // 1. çubuk: dolu dilim / bar 1: filled wedge
        ShapePath {
            strokeColor: "transparent"
            fillColor: s.cubukRengi(1)
            startX: s.mx; startY: s.my
            PathAngleArc { centerX: s.mx; centerY: s.my; radiusX: 3.6 * s.b; radiusY: 3.6 * s.b
                           startAngle: -135; sweepAngle: 90; moveToStart: false }
            PathLine { x: s.mx; y: s.my }
        }
        ShapePath {
            strokeColor: s.cubukRengi(2); strokeWidth: s.kalinlik; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: s.mx; centerY: s.my; radiusX: 6.4 * s.b; radiusY: 6.4 * s.b; startAngle: -135; sweepAngle: 90 }
        }
        ShapePath {
            strokeColor: s.cubukRengi(3); strokeWidth: s.kalinlik; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: s.mx; centerY: s.my; radiusX: 9.4 * s.b; radiusY: 9.4 * s.b; startAngle: -135; sweepAngle: 90 }
        }
        ShapePath {
            strokeColor: s.cubukRengi(4); strokeWidth: s.kalinlik; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: s.mx; centerY: s.my; radiusX: 12.4 * s.b; radiusY: 12.4 * s.b; startAngle: -135; sweepAngle: 90 }
        }
        // Kapalıysa çapraz çizgi / slash when off
        ShapePath {
            strokeColor: s.kapali ? s.renk : "transparent"; strokeWidth: s.kalinlik; capStyle: ShapePath.RoundCap
            startX: 2.5 * s.b; startY: 2.5 * s.b
            PathLine { x: 13.5 * s.b; y: 13.5 * s.b }
        }
    }

    // Kilit rozeti / lock badge
    Item {
        visible: s.kilit
        width: 7 * s.b; height: 8 * s.b
        x: s.width - width + 1.5 * s.b
        y: s.height - height + 0.5 * s.b
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {   // halka / shackle
                strokeColor: s.renk; strokeWidth: 1.2 * s.b; fillColor: "transparent"
                PathAngleArc { centerX: 3.5 * s.b; centerY: 3.4 * s.b; radiusX: 1.9 * s.b; radiusY: 1.9 * s.b; startAngle: 180; sweepAngle: 180 }
            }
        }
        Rectangle {   // gövde / body
            x: 0.4 * s.b; y: 3.6 * s.b
            width: 6.2 * s.b; height: 4.4 * s.b
            radius: 1 * s.b
            color: s.renk
        }
    }
}
