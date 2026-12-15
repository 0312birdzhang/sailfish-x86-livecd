import QtQuick 2.0
import Nemo.DBus 2.0

DBusInterface {
    id: wifi
    bus: DBus.SystemBus
    service: "org.sailfishlive.Wifi"
    path: "/Wifi"
    iface: service
    property bool busy: false
    property bool powered: false
    property string connectedName: ""
    property var networks: []
    property string problem: ""
    property bool connecting: false
    property double deadline: 0

    function send(action, point, password) {
        if (busy) return
        busy = true
        if (action !== "status") problem = ""
        var payload = JSON.stringify({action: action, id: point, password: password})
        call("Request", [payload], function(reply) {
            busy = false
            var result = JSON.parse(reply)
            if (result.connecting) {
                deadline = Date.now() + 40000
                connecting = true
                return
            }
            if (result.enabled !== undefined) powered = result.enabled
            if (result.error) {
                problem = result.error
                if (result.enabled !== undefined) {
                    networks = []
                    connectedName = ""
                }
                return
            }
            if (problem === "bridge" || problem === "missing" || problem === "blocked") problem = ""
            networks = result.networks
            connectedName = networks.length && networks[0].connected ? networks[0].name : ""
            if (connectedName || !powered || action === "disconnect") {
                connecting = false
                deadline = 0
            } else if (deadline && (Date.now() > deadline || result.state === 120)) {
                connecting = false
                deadline = 0
                problem = "failed"
            } else {
                connecting = deadline > 0 || (result.state >= 40 && result.state < 100)
            }
        }, function() {
            busy = false
            problem = "bridge"
        })
    }
}
