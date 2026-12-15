import QtQuick 2.0
import Sailfish.Silica 1.0

Page {
    id: page
    allowedOrientations: Orientation.All
    property bool showAddNetworkDialog
    readonly property bool zh: Qt.locale().name.indexOf("zh") === 0
    function tr(cn, en) { return zh ? cn : en }
    function message() {
        switch (wifi.problem) {
        case "missing": return tr("未检测到可用的无线网卡", "No Wi-Fi adapter available")
        case "blocked": return tr("无线网卡已被硬件禁用", "Wi-Fi blocked by hardware")
        case "bridge": return tr("无法访问无线服务", "Wi-Fi service unavailable")
        case "gone": return tr("网络已消失，请重新扫描", "Network no longer available. Scan again.")
        case "unsupported": return tr("暂不支持此加密方式", "Unsupported security type")
        case "": break
        default: return tr("操作失败，请检查密码后重试", "Request failed. Check the password and retry.")
        }
        if (wifi.connecting) return tr("正在连接…", "Connecting…")
        if (wifi.powered && !wifi.networks.length) return tr("尚未发现网络，下拉重新扫描", "No networks yet. Pull down to scan.")
        return ""
    }
    HostWifi { id: wifi }
    Component.onCompleted: wifi.send("scan")
    Timer {
        running: page.status === PageStatus.Active && Qt.application.active
        repeat: true
        interval: wifi.connecting || !wifi.networks.length ? 2500 : 6000
        onTriggered: wifi.send("status")
    }
    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height
        PullDownMenu {
            MenuItem {
                text: page.tr("重新扫描", "Scan again")
                enabled: wifi.powered && !wifi.busy
                onClicked: wifi.send("scan")
            }
        }
        Column {
            id: column
            width: parent.width
            PageHeader { title: "WLAN" }
            TextSwitch {
                text: "Wi-Fi"
                automaticCheck: false
                checked: wifi.powered
                enabled: !wifi.busy
                description: page.message()
                onClicked: wifi.send(checked ? "off" : "on")
            }
            Repeater {
                model: wifi.networks
                BackgroundItem {
                    width: column.width
                    height: Theme.itemSizeMedium
                    Label {
                        x: Theme.horizontalPageMargin
                        width: parent.width - 2*x
                        anchors.verticalCenter: parent.verticalCenter
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: modelData.connected ? Theme.highlightColor : Theme.primaryColor
                        text: modelData.strength + "%   " + (modelData.connected ? page.tr("已连接 · ", "Connected · ") : "") + modelData.name
                    }
                    onClicked: pageStack.push(confirm, {network: modelData})
                }
            }
        }
        VerticalScrollDecorator {}
    }
    Component {
        id: confirm
        Dialog {
            id: dialog
            property var network
            readonly property bool needsKey: !network.connected && network.mode !== "open"
            canAccept: !wifi.busy && (!needsKey || (network.mode !== "unsupported" && (key.text.length > 0 || network.saved)))
            Column {
                width: parent.width
                DialogHeader { acceptText: network.connected ? page.tr("断开", "Disconnect") : page.tr("连接", "Connect") }
                Label {
                    x: Theme.horizontalPageMargin
                    width: parent.width - 2*x
                    textFormat: Text.PlainText
                    wrapMode: Text.WrapAnywhere
                    text: network.name
                }
                Label {
                    x: Theme.horizontalPageMargin
                    width: parent.width - 2*x
                    wrapMode: Text.Wrap
                    color: Theme.secondaryColor
                    text: network.mode === "unsupported" ? page.tr("暂不支持此加密方式", "Unsupported security type") : network.mode === "open" ? page.tr("开放网络", "Open network") : network.mode.toUpperCase()
                }
                PasswordField {
                    id: key
                    width: parent.width
                    visible: dialog.needsKey && network.mode !== "unsupported"
                    placeholderText: network.saved ? page.tr("留空使用已保存的密码", "Leave blank to reuse saved password") : page.tr("密码", "Password")
                }
            }
            onAccepted: wifi.send(network.connected ? "disconnect" : "connect", network.id, key.text)
        }
    }
}
