/*
 * Eşleştirilmiş bir Bluetooth cihazı: tıklayınca açılır, Bağlan / Bağlantıyı kes.
 * A paired Bluetooth device: expands on click, Connect / Disconnect.
 * cihaz: BluezQt.Device ya da aynı adlı alanları olan nesne (test) / or an object with the same fields (tests)
 */
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "ceviri.js" as C
import "yardimci.js" as Y

Rectangle {
    id: s
    required property var cihaz
    property bool secili: false
    property bool bekliyor: false
    property string hata: ""
    signal sec()
    signal degistir()

    readonly property bool bagli: cihaz ? cihaz.connected : false
    readonly property int pil: cihaz && cihaz.battery ? cihaz.battery.percentage : -1
    readonly property color metin: Kirigami.Theme.textColor

    width: ListView.view ? ListView.view.width : 320
    height: ust.height + (secili ? alt.implicitHeight + 14 : 0)
    clip: true
    radius: 6
    color: secili ? Y.saydam(metin, 0.06) : fare.containsMouse ? Y.saydam(metin, 0.04) : "transparent"
    Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: 120 } }

    onBagliChanged: { bekliyor = false; hata = ""; }

    Rectangle {
        visible: s.bagli
        x: 0; y: (ust.height - height) / 2
        width: 3; height: 18; radius: 1.5
        color: Kirigami.Theme.highlightColor
    }

    MouseArea {
        id: fare
        width: parent.width
        height: ust.height
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: s.sec()
    }

    RowLayout {
        id: ust
        width: parent.width
        height: 56
        spacing: 14
        Kirigami.Icon {
            Layout.leftMargin: 14
            implicitWidth: 24; implicitHeight: 24
            source: (s.cihaz && s.cihaz.icon ? s.cihaz.icon : "bluetooth") + "-symbolic"
            fallback: "bluetooth-symbolic"
            isMask: true
            color: s.metin
        }
        ColumnLayout {
            spacing: 1
            Layout.fillWidth: true
            Text {
                text: s.cihaz ? s.cihaz.name : ""
                color: s.metin
                font.weight: s.bagli ? Font.DemiBold : Font.Normal
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
            Text {
                text: s.bekliyor ? C.t("baglaniyor")
                    : s.bagli ? C.t("bagli") + (s.pil >= 0 ? " · " + C.f("pilYuzde", s.pil) : "")
                    : C.t("eslesmis")
                color: Y.saydam(s.metin, 0.7)
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                Layout.fillWidth: true
                elide: Text.ElideRight
            }
        }
        Yukleniyor {
            visible: s.bekliyor
            Layout.rightMargin: 14
            width: 16; height: 16
        }
    }

    ColumnLayout {
        id: alt
        y: ust.height
        x: 14
        width: parent.width - 28
        spacing: 8
        opacity: s.secili ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 160 } }
        Text {
            visible: s.hata !== ""
            text: s.hata
            color: Kirigami.Theme.negativeTextColor
            wrapMode: Text.WordWrap
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            Layout.fillWidth: true
        }
        RowLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: 4
            Item { Layout.fillWidth: true }
            Dugme {
                tur: s.bagli ? "normal" : "vurgulu"
                enabled: !s.bekliyor
                text: s.bagli ? C.t("kes") : C.t("baglan")
                Layout.preferredWidth: 132
                onClicked: { s.bekliyor = true; s.hata = ""; s.degistir(); }
            }
        }
    }
}
