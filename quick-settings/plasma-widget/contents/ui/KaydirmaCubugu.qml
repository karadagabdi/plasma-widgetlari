/*
 * İnce, üzerine gelince kalınlaşan kaydırma çubuğu (Windows 11) / thin scrollbar that widens on hover.
 */
import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import "yardimci.js" as Y

T.ScrollBar {
    id: c
    hoverEnabled: true
    implicitWidth: 10
    padding: 2
    minimumSize: 0.1
    policy: T.ScrollBar.AsNeeded
    visible: size < 1
    contentItem: Rectangle {
        implicitWidth: c.hovered || c.pressed ? 6 : 2
        radius: width / 2
        x: c.width - width - 2
        color: Y.saydam(Kirigami.Theme.textColor, c.pressed ? 0.6 : 0.45)
        opacity: c.active || c.hovered ? 1 : 0.35
        Behavior on implicitWidth { NumberAnimation { duration: 120 } }
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }
}
