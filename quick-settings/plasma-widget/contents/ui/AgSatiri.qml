/*
 * Wi-Fi listesindeki bir ağ (Windows 11): tıklayınca yumuşakça açılır; Bağlan / parola / Bağlantıyı kes.
 * One network in the Wi-Fi list (Windows 11): expands smoothly on click; Connect / password / Disconnect.
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import "ceviri.js" as C
import "yardimci.js" as Y

Rectangle {
    id: s
    required property string ssid
    required property int sinyal
    required property string guvenlik
    required property bool kayitli
    required property bool bagli
    property bool secili: false
    property bool baglaniyor: false
    property string hata: ""            // "parola", "basarisiz", "kurumsal", …
    signal sec()
    signal baglan(string parola)
    signal kes()
    signal unut()
    signal ayarlar()

    readonly property bool sifreli: guvenlik === "psk" || guvenlik === "sae" || guvenlik === "wep"
    readonly property bool kurumsal: guvenlik === "kurumsal"
    readonly property bool parolaIste: !bagli && !baglaniyor && ((sifreli && !kayitli) || hata === "parola")
    readonly property color metin: Kirigami.Theme.textColor

    readonly property string altMetin: {
        if (baglaniyor) return C.t("baglaniyor");
        if (bagli) return guvenlik === "acik" ? C.t("bagliAcik") : C.t("bagliGuvenli");
        if (kurumsal) return C.t("kurumsal");
        if (kayitli) return C.t("kayitli") + (guvenlik === "acik" ? "" : " · " + C.t("guvenli"));
        return guvenlik === "acik" || guvenlik === "owe" ? C.t("acikAg") : C.t("guvenli");
    }

    width: ListView.view ? ListView.view.width : 320
    height: ust.height + (secili ? alt.implicitHeight + 14 : 0)
    clip: true
    radius: 6
    color: secili ? Y.saydam(metin, 0.06) : fare.containsMouse ? Y.saydam(metin, 0.04) : "transparent"
    Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: 120 } }

    onSeciliChanged: {
        if (secili && parolaIste) Qt.callLater(() => parolaAlani.forceActiveFocus());
        if (!secili) parolaAlani.text = "";
    }
    onHataChanged: if (hata === "parola") { parolaAlani.selectAll(); parolaAlani.forceActiveFocus(); }

    // Bağlı satırın solunda vurgu çizgisi (Windows'taki gibi) / accent pill left of the connected row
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
        SinyalSimgesi {
            Layout.leftMargin: 14
            width: 24; height: 24
            implicitWidth: 24; implicitHeight: 24
            sinyal: s.sinyal
            kilit: s.guvenlik !== "acik" && s.guvenlik !== "owe"
        }
        ColumnLayout {
            spacing: 1
            Layout.fillWidth: true
            Text {
                text: s.ssid
                color: s.metin
                font.weight: s.bagli ? Font.DemiBold : Font.Normal
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
            Text {
                text: s.altMetin
                color: Y.saydam(s.metin, 0.7)
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }
        Yukleniyor {
            visible: s.baglaniyor
            Layout.rightMargin: 14
            width: 16; height: 16
        }
    }

    ColumnLayout {
        id: alt
        y: ust.height
        x: 14
        width: parent.width - 28
        spacing: 10
        opacity: s.secili ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 160 } }

        // Parola / password
        T.TextField {
            id: parolaAlani
            visible: s.parolaIste
            Layout.fillWidth: true
            implicitHeight: 34
            leftPadding: 10
            rightPadding: 38
            echoMode: gozDugmesi.checked ? TextInput.Normal : TextInput.Password
            placeholderText: C.t("parolaGir")
            placeholderTextColor: Y.saydam(s.metin, 0.55)
            color: s.metin
            selectionColor: Kirigami.Theme.highlightColor
            selectedTextColor: Kirigami.Theme.highlightedTextColor
            font: Kirigami.Theme.defaultFont
            verticalAlignment: TextInput.AlignVCenter
            onAccepted: if (ileriDugmesi.enabled) ileriDugmesi.clicked()
            Keys.onEscapePressed: s.sec()
            background: Rectangle {
                radius: 4
                color: parolaAlani.activeFocus ? Qt.tint(Kirigami.Theme.backgroundColor, Qt.rgba(0, 0, 0, 0.15))
                                               : Y.saydam(s.metin, 0.06)
                border.width: 1
                border.color: Y.saydam(s.metin, 0.1)
                // Templates yer tutucuyu çizmez / Templates don't draw the placeholder
                Text {
                    x: parolaAlani.leftPadding
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - parolaAlani.leftPadding - parolaAlani.rightPadding
                    visible: parolaAlani.text.length === 0 && !parolaAlani.preeditText
                    text: parolaAlani.placeholderText
                    color: parolaAlani.placeholderTextColor
                    font: parolaAlani.font
                    elide: Text.ElideRight
                }
                // Windows'taki gibi odakta alt çizgi vurgulu / accent underline on focus, as in Windows
                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 1; rightMargin: 1 }
                    height: parolaAlani.activeFocus ? 2 : 1
                    radius: 1
                    color: parolaAlani.activeFocus ? Kirigami.Theme.highlightColor : Y.saydam(s.metin, 0.45)
                }
            }
            Dugme {
                id: gozDugmesi
                anchors.right: parent.right
                anchors.rightMargin: 3
                anchors.verticalCenter: parent.verticalCenter
                width: 28; height: 28
                tur: "duz"
                checkable: true
                simge: checked ? "view-hidden-symbolic" : "view-visible-symbolic"
                ipucu: C.t("parolaGoster")
                visible: parolaAlani.text.length > 0
                focusPolicy: Qt.NoFocus
            }
        }

        Text {
            visible: s.hata !== "" && !s.baglaniyor
            text: s.hata === "parola" ? C.t("hataParola") : s.hata === "kurumsal" ? C.t("kurumsalAciklama") : C.t("hataGenel")
            color: Kirigami.Theme.negativeTextColor
            wrapMode: Text.WordWrap
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            Layout.fillWidth: true
        }
        Text {
            visible: s.kurumsal && !s.kayitli && !s.bagli && s.hata === ""
            text: C.t("kurumsalAciklama")
            color: Y.saydam(s.metin, 0.75)
            wrapMode: Text.WordWrap
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            Layout.fillWidth: true
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: 4
            spacing: 8
            Dugme {
                visible: s.kayitli && !s.baglaniyor
                tur: "duz"
                text: C.t("unut")
                onClicked: s.unut()
            }
            Item { Layout.fillWidth: true }
            Dugme {
                visible: s.parolaIste
                text: C.t("iptal")
                onClicked: s.sec()
            }
            Dugme {
                id: ileriDugmesi
                visible: s.parolaIste
                tur: "vurgulu"
                text: C.t("ileri")
                // WPA en az 8 karakter, WEP 5 / WPA needs at least 8 characters, WEP 5
                enabled: parolaAlani.text.length >= (s.guvenlik === "wep" ? 5 : 8)
                onClicked: s.baglan(parolaAlani.text)
            }
            Dugme {
                visible: s.kurumsal && !s.kayitli && !s.bagli
                tur: "vurgulu"
                text: C.t("ayarlardaAc")
                onClicked: s.ayarlar()
            }
            Dugme {
                visible: !s.bagli && !s.parolaIste && !(s.kurumsal && !s.kayitli)
                enabled: !s.baglaniyor
                tur: "vurgulu"
                text: C.t("baglan")
                Layout.preferredWidth: 132
                onClicked: s.baglan("")
            }
            Dugme {
                visible: s.bagli
                text: C.t("kes")
                Layout.preferredWidth: 132
                onClicked: s.kes()
            }
        }
    }
}
