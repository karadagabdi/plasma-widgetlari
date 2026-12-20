/*
 * Alt sayfa başlığı: geri oku, başlık, sağda isteğe bağlı denetimler.
 * Sub-page header: back arrow, title, optional controls on the right.
 */
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "ceviri.js" as C

RowLayout {
    id: b
    property string baslik: ""
    default property alias sag: sagAlan.data
    signal geri()
    spacing: 8
    implicitHeight: 52

    Dugme {
        tur: "duz"
        simge: "go-previous-symbolic"
        ipucu: C.t("geri")
        Layout.leftMargin: 10
        onClicked: b.geri()
        Accessible.name: C.t("geri")
    }
    Text {
        text: b.baslik
        color: Kirigami.Theme.textColor
        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.15
        font.weight: Font.DemiBold
        elide: Text.ElideRight
        Layout.fillWidth: true
    }
    RowLayout {
        id: sagAlan
        spacing: 8
        Layout.rightMargin: 18
    }
}
