/*
 * Windows 11 tarzı hoparlör: ses düzeyine göre 0-3 dalga, sessizde çarpı.
 * Windows 11 style speaker: 0-3 waves by volume, a cross when muted.
 */
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

Item {
    id: s
    property int ses: 50            // 0-100+
    property bool sessiz: false
    property color renk: Kirigami.Theme.textColor
    implicitWidth: 16
    implicitHeight: 16

    readonly property int dalga: sessiz || ses <= 0 ? 0 : ses < 34 ? 1 : ses < 67 ? 2 : 3
    readonly property real b: width / 16
    readonly property real k: 1.3 * b     // çizgi kalınlığı / stroke width

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {   // gövde / body
            strokeColor: s.renk; strokeWidth: s.k; fillColor: "transparent"; joinStyle: ShapePath.RoundJoin
            startX: 1.2 * s.b; startY: 5.8 * s.b
            PathLine { x: 4.2 * s.b; y: 5.8 * s.b }
            PathLine { x: 8.0 * s.b; y: 2.4 * s.b }
            PathLine { x: 8.0 * s.b; y: 13.6 * s.b }
            PathLine { x: 4.2 * s.b; y: 10.2 * s.b }
            PathLine { x: 1.2 * s.b; y: 10.2 * s.b }
            PathLine { x: 1.2 * s.b; y: 5.8 * s.b }
        }
        ShapePath {
            strokeColor: s.dalga >= 1 ? s.renk : "transparent"; strokeWidth: s.k; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: 8 * s.b; centerY: 8 * s.b; radiusX: 2.4 * s.b; radiusY: 2.4 * s.b; startAngle: -50; sweepAngle: 100 }
        }
        ShapePath {
            strokeColor: s.dalga >= 2 ? s.renk : "transparent"; strokeWidth: s.k; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: 8 * s.b; centerY: 8 * s.b; radiusX: 4.6 * s.b; radiusY: 4.6 * s.b; startAngle: -50; sweepAngle: 100 }
        }
        ShapePath {
            strokeColor: s.dalga >= 3 ? s.renk : "transparent"; strokeWidth: s.k; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: 8 * s.b; centerY: 8 * s.b; radiusX: 6.8 * s.b; radiusY: 6.8 * s.b; startAngle: -50; sweepAngle: 100 }
        }
        ShapePath {   // sessiz çarpısı / mute cross
            strokeColor: s.sessiz ? s.renk : "transparent"; strokeWidth: s.k; capStyle: ShapePath.RoundCap
            startX: 10.6 * s.b; startY: 5.9 * s.b
            PathLine { x: 14.8 * s.b; y: 10.1 * s.b }
            PathMove { x: 14.8 * s.b; y: 5.9 * s.b }
            PathLine { x: 10.6 * s.b; y: 10.1 * s.b }
        }
    }
}
