import QtQuick 2.0
import Sailfish.Silica 1.0
import com.jolla.settings 1.0

SettingsToggle {
    id: toggle
    name: "WLAN"
    activeText: wifi.connectedName
    icon.source: "image://theme/icon-m-wlan"
    active: wifi.connectedName.length > 0
    checked: wifi.powered
    onToggled: wifi.send(checked ? "off" : "on")
    menu: ContextMenu {
        SettingsMenuItem { onClicked: toggle.goToSettings() }
    }
    HostWifi { id: wifi }
    Timer {
        running: toggle.visible
        triggeredOnStart: true
        interval: 8000
        repeat: true
        onTriggered: wifi.send("status")
    }
}
