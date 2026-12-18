#!/bin/bash
# Run after merging the container, before creating the compressed filesystem.
set -euo pipefail
host=$1
guest=$host/opt/sailfish/rootfs
pages=usr/share/jolla-settings/pages/wlan
for file in usr/sbin/wpa_supplicant usr/bin/iptsd usr/local/bin/sfos-wifi \
    etc/systemd/system/sfos-wifi@.service etc/systemd/system/sfos-wifi.socket \
    opt/sailfish/rootfs/usr/local/bin/sfos-wifi-proxy \
    opt/sailfish/rootfs/etc/dbus-1/system.d/org.sailfishlive.Wifi.conf \
    opt/sailfish/rootfs/usr/share/dbus-1/system-services/org.sailfishlive.Wifi.service \
    opt/sailfish/rootfs/usr/share/sailfish-live/stock-hints/ReturnToHomeHint.qml \
    opt/sailfish/rootfs/usr/share/sailfish-browser/shared/BrowserWindow.qml; do
    [[ -s $host/$file ]] || { echo "Missing live image file: $file" >&2; exit 1; }
done
for page in HostWifi.qml mainpage.qml WlanSwitch.qml; do
    cmp "$(dirname "$0")/../overlay/sailfish/$pages/$page" "$guest/$pages/$page"
done
grep -Fq '(_wallpaperItem.rotation + _rotatingItem.rotation) % 360' \
    "$guest/usr/lib/qt5/qml/Sailfish/Silica/private/ReturnToHomeHint.qml" || {
    echo 'Missing swipe-home hint rotation adjustment' >&2
    exit 1
}
browser_window="$guest/usr/share/sailfish-browser/shared/BrowserWindow.qml"
[[ $(grep -Fxc '    _backgroundColor: "transparent"' "$browser_window") -eq 1 ]] || {
    echo 'Missing transparent Sailfish browser window background' >&2
    exit 1
}
