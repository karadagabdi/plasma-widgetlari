/*
 * Tıklayınca açılan takvim — Plasma'nın Dijital Saat widget'ındaki takvimin aynısı.
 * Calendar popup opened on click — the same calendar as Plasma's Digital Clock widget.
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.workspace.calendar as PlasmaCalendar
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami

PlasmaExtras.Representation {
    id: takvim

    property date bugun: new Date()
    property bool acik: false     // PlasmoidItem.expanded

    Layout.minimumWidth: Kirigami.Units.gridUnit * 22
    Layout.maximumWidth: Kirigami.Units.gridUnit * 80
    Layout.minimumHeight: Kirigami.Units.gridUnit * 25
    Layout.maximumHeight: Kirigami.Units.gridUnit * 40

    collapseMarginsHint: true

    // Dijital Saat'teki gibi: üst kenar boşluğunu korur / as in Digital Clock: keeps the top margin
    header: Item {}

    // Açılıp kapanınca bugüne dön / back to today whenever the popup opens or closes
    onAcikChanged: ay.resetToToday()

    FocusScope {
        anchors.fill: parent
        onActiveFocusChanged: if (activeFocus) ay.forceActiveFocus()

        PlasmaCalendar.MonthView {
            id: ay
            anchors {
                fill: parent
                leftMargin: Kirigami.Units.smallSpacing
                rightMargin: Kirigami.Units.smallSpacing
                bottomMargin: Kirigami.Units.smallSpacing
            }
            borderOpacity: 0.25
            today: takvim.bugun
            firstDayOfWeek: Qt.locale().firstDayOfWeek
            // Saat'teki başlık: ay adı, yapılandır ve sabitle düğmeleri
            // Clock-style header: month name, configure and pin buttons
            showDigitalClockHeader: true
            digitalClock: Plasmoid
        }
    }
}
