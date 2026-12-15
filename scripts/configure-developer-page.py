"""Adapt the SDK settings page in both fresh and cached root filesystems."""
from pathlib import Path
import sys

page = Path(sys.argv[1]) / 'usr/share/jolla-settings/pages/developermode/developermode.qml'
qml = page.read_text()
start = qml.index('                NetworkAddressField {', qml.index('settings_developermode-la-network'))
end = qml.index('\n            }', start)
fields = qml[start:end]
if 'developerModeSettings.wlanIpAddress' not in fields and 'id: ubuntuAddress' not in fields:
    raise SystemExit('Unexpected Developer mode network fields')
qml = qml[:start] + '''                NetworkAddressField {
                    id: ubuntuAddress
                    icon: 'image://theme/icon-m-wlan'
                    caption: "Ubuntu IPv4 · Sailfish SSH 22"
                    readOnly: true
                    visible: root.showDeveloperModeSettings

                    Timer {
                        interval: 2000
                        repeat: true
                        triggeredOnStart: true
                        running: root.status === PageStatus.Active && ubuntuAddress.visible
                        onTriggered: ubuntuAddress.text = TextFileReader.readContent("/run/host-resolve/ipv4").trim() || "—"
                    }
                }''' + qml[end:]
if 'usbIpAddress.text =' in qml:
    start = qml.index('        // Need to set the text here')
    end = qml.index('\n    }', qml.index('usbIpAddress.text =', start))
    qml = qml[:start].rstrip() + qml[end:]
page.write_text(qml)
