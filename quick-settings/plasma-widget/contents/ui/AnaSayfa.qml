/*
 * Ana sayfa: kutucuklar, parlaklık ve ses kaydırıcıları (Windows 11 Hızlı Ayarlar).
 * Main page: tiles, brightness and volume sliders (Windows 11 Quick Settings).
 */
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "ceviri.js" as C

Item {
    id: sayfa
    required property QtObject arka
    signal ac(string ad)
    readonly property real istenenYukseklik: icerik.implicitHeight + 2 * 20
    implicitHeight: istenenYukseklik

    ColumnLayout {
        id: icerik
        // Üste sabit: sayfa uzasa bile satırlar aralanmaz / pinned to the top: rows never spread apart
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 20 }
        spacing: 22

        GridLayout {
            Layout.fillWidth: true
            columns: 3
            columnSpacing: 12
            rowSpacing: 14
            uniformCellWidths: true

            Kutucuk {
                Layout.fillWidth: true
                visible: sayfa.arka.wifiVar
                wifiSinyal: sayfa.arka.wifiAcik && sayfa.arka.wifiAdi ? sayfa.arka.wifiSinyal : 0
                wifiKapali: !sayfa.arka.wifiAcik
                etiket: sayfa.arka.wifiAcik && sayfa.arka.wifiAdi ? sayfa.arka.wifiAdi : C.t("wifi")
                acik: sayfa.arka.wifiAcik
                bolunmus: true
                onDegistir: sayfa.arka.wifiAc(!acik)
                onAyrinti: sayfa.ac("wifi")
            }
            Kutucuk {
                Layout.fillWidth: true
                visible: sayfa.arka.btVar
                simge: "bluetooth-symbolic"
                etiket: sayfa.arka.btAcik && sayfa.arka.btAdi ? sayfa.arka.btAdi : C.t("bluetooth")
                acik: sayfa.arka.btAcik
                bolunmus: true
                onDegistir: sayfa.arka.btAc(!acik)
                onAyrinti: sayfa.ac("bluetooth")
            }
            Kutucuk {
                Layout.fillWidth: true
                simge: "airplane-mode-symbolic"
                etiket: C.t("ucak")
                acik: sayfa.arka.ucak
                onDegistir: sayfa.arka.ucakDegistir()
            }
            Kutucuk {
                Layout.fillWidth: true
                visible: sayfa.arka.enerjiVar
                simge: "power-profile-power-saver-symbolic"
                etiket: C.t("enerji")
                acik: sayfa.arka.enerjiTasarrufu
                onDegistir: sayfa.arka.enerjiDegistir()
            }
            Kutucuk {
                Layout.fillWidth: true
                visible: sayfa.arka.geceVar
                simge: "night-light-symbolic"
                etiket: C.t("gece")
                acik: sayfa.arka.geceAcik
                onDegistir: sayfa.arka.geceDegistir()
            }
            Kutucuk {
                Layout.fillWidth: true
                simge: "notifications-disabled-symbolic"
                etiket: C.t("rahatsiz")
                acik: sayfa.arka.rahatsiz
                onDegistir: sayfa.arka.rahatsizDegistir()
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 6

            // Parlaklık / brightness
            RowLayout {
                visible: sayfa.arka.parlaklikVar
                spacing: 4
                Kirigami.Icon {
                    source: "display-brightness-symbolic"
                    isMask: true
                    color: Kirigami.Theme.textColor
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 22
                    implicitWidth: 22; implicitHeight: 22
                    Accessible.name: C.t("parlaklik")
                }
                Kaydirici {
                    Layout.fillWidth: true
                    from: 1
                    deger: sayfa.arka.parlaklik
                    onDegerSecildi: v => sayfa.arka.parlaklikAyarla(v)
                    Accessible.name: C.t("parlaklik")
                }
                Item { Layout.preferredWidth: 32; Layout.preferredHeight: 32 }
            }

            // Ses / volume
            RowLayout {
                spacing: 4
                Dugme {
                    tur: "duz"
                    ipucu: sayfa.arka.sessiz ? C.t("sesiAc") : C.t("sesiKapat")
                    enabled: sayfa.arka.sesVar
                    onClicked: sayfa.arka.sessizDegistir()
                    Accessible.name: ipucu
                    HoparlorSimgesi {
                        anchors.centerIn: parent
                        width: 22; height: 22
                        ses: sayfa.arka.ses
                        sessiz: sayfa.arka.sessiz
                        renk: Kirigami.Theme.textColor
                    }
                }
                Kaydirici {
                    Layout.fillWidth: true
                    enabled: sayfa.arka.sesVar
                    deger: sayfa.arka.ses
                    onDegerSecildi: v => sayfa.arka.sesAyarla(v)
                    Accessible.name: C.t("ses")
                }
                Dugme {
                    tur: "duz"
                    simge: "go-next-symbolic"
                    simgeBoyu: 16
                    ipucu: C.t("sesCikisi")
                    onClicked: sayfa.ac("ses")
                    Accessible.name: C.t("sesCikisi")
                }
            }
        }
    }
}
