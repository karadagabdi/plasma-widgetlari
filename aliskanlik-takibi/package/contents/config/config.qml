import QtQuick
import org.kde.plasma.configuration
import "../ui/ceviri.js" as C

ConfigModel {
    ConfigCategory {
        name: C.t("general")
        icon: "configure"
        source: "configGeneral.qml"
    }
}
