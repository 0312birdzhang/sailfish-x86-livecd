#!/bin/bash
# Run after merging the container, before creating the compressed filesystem.
set -euo pipefail
host=$1
guest=$host/opt/sailfish/rootfs
pages=usr/share/jolla-settings/pages/wlan
for file in usr/sbin/wpa_supplicant usr/bin/iptsd usr/local/bin/sfos-wifi \
    etc/X11/xorg.conf.d/50-gpd-touch.conf \
    etc/modprobe.d/gpd-pocket1-audio.conf \
    usr/local/share/gpd-pocket1/gpd-audio-fix.sh \
    etc/systemd/system/sfos-wifi@.service etc/systemd/system/sfos-wifi.socket \
    opt/sailfish/rootfs/usr/local/bin/sfos-wifi-proxy \
    opt/sailfish/rootfs/etc/dbus-1/system.d/org.sailfishlive.Wifi.conf \
    opt/sailfish/rootfs/usr/share/dbus-1/system-services/org.sailfishlive.Wifi.service \
    opt/sailfish/rootfs/usr/share/sailfish-live/stock-hints/ReturnToHomeHint.qml \
    opt/sailfish/rootfs/usr/share/sailfish-browser/shared/BrowserWindow.qml \
    opt/sailfish/rootfs/usr/bin/harbour-musicfox \
    opt/sailfish/rootfs/usr/libexec/musicfox-daemon \
    opt/sailfish/rootfs/usr/bin/ibaotv-native \
    opt/sailfish/rootfs/usr/local/bin/opencode \
    opt/sailfish/rootfs/home/defaultuser/.opencode/bin/opencode \
    opt/sailfish/rootfs/home/defaultuser/.opencode/bin/opencode2 \
    opt/sailfish/rootfs/lib64/ld-linux-x86-64.so.2 \
    opt/sailfish/rootfs/lib/x86_64-linux-gnu/libc.so.6 \
    opt/sailfish/rootfs/etc/pulse/ia32_oracle_corporation_virtualbox_1.pa \
    opt/sailfish/rootfs/usr/share/alsa/ucm2/ucm.conf \
    opt/sailfish/rootfs/usr/share/alsa/ucm2/lib/generic.conf \
    opt/sailfish/rootfs/usr/share/alsa/ucm2/conf.d/chtrt5645/chtrt5645.conf \
    opt/sailfish/rootfs/usr/share/alsa/ucm2/gpd-pocket/HiFi.conf; do
    [[ -s $host/$file ]] || { echo "Missing live image file: $file" >&2; exit 1; }
done
gpd_module=$(printf '%s\n' \
    "$host"/usr/lib/modules/*-generic/kernel/sound/soc/intel/boards/snd-soc-sst-cht-bsw-rt5645.ko.zst |
    sort -V | tail -1)
[[ -s "$gpd_module" ]] || {
    echo 'Missing GPD Pocket RT5645 SST kernel module' >&2
    exit 1
}
grep -Fq 'snd_intel_dspcfg.dsp_driver=2' "$(dirname "$0")/../boot/grub.cfg" || {
    echo 'Missing GPD Pocket legacy SST boot parameter' >&2
    exit 1
}
grep -Fq 'dsp_driver=2' "$host/etc/modprobe.d/gpd-pocket1-audio.conf" || {
    echo 'Missing GPD Pocket legacy SST audio selection' >&2
    exit 1
}
grep -Fq 'apply_audio_fix' "$host/usr/local/bin/sailfish-session" || {
    echo 'Missing GPD Pocket audio initialization in sailfish-session' >&2
    exit 1
}
grep -Fq 'gpd-pulseaudio.pa' "$host/usr/local/bin/sailfish-session" || {
    echo 'Missing dynamic RT5645 card selection for Sailfish PulseAudio' >&2
    exit 1
}
grep -Fq 'xrandr --output "$output" --rotate right' "$host/usr/local/bin/sailfish-session" || {
    echo 'Missing portrait output rotation in sailfish-session' >&2
    exit 1
}
grep -Fq 'Driver "libinput"' "$host/etc/X11/xorg.conf.d/50-gpd-touch.conf" || {
    echo 'Missing libinput driver in touchscreen configuration' >&2
    exit 1
}
grep -Fq 'Option "CalibrationMatrix" "0 1 0 -1 0 1 0 0 1"' "$host/etc/X11/xorg.conf.d/50-gpd-touch.conf" || {
    echo 'Missing rotated touchscreen CalibrationMatrix' >&2
    exit 1
}
grep -Fq 'LD_LIBRARY_PATH=/lib/x86_64-linux-gnu:/lib64' "$guest/usr/local/bin/opencode" || {
    echo 'Missing 64-bit loader setup in opencode wrapper' >&2
    exit 1
}
grep -Fq 'exec /home/defaultuser/.opencode/bin/opencode "$@"' "$guest/usr/local/bin/opencode" || {
    echo 'opencode wrapper does not launch the bundled binary' >&2
    exit 1
}
[[ $(head -c 4 "$guest/home/defaultuser/.opencode/bin/opencode" | od -An -tx1 | tr -d ' \n') == 7f454c46 ]] || {
    echo 'Bundled opencode binary is not an ELF executable' >&2
    exit 1
}
for package in harbour-musicfox ibaotv-native ffmpeg-tools mpris-qt5 mpris-qt5-qml-plugin; do
    grep -Eq "^${package}"$'\t' "$guest/etc/sailfish-live-packages.tsv" || {
        echo "Missing installed Sailfish package: $package" >&2
        exit 1
    }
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
