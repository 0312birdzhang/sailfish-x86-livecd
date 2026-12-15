#!/usr/bin/env bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

dpkg --configure -a
apt-get update
apt-get install -y --no-install-recommends \
    linux-image-generic linux-firmware casper systemd-sysv systemd-container systemd-resolved \
    dbus xserver-xorg-core xserver-xorg-input-libinput \
    xserver-xorg-video-fbdev xserver-xorg-video-vesa \
    xinit xauth x11-xserver-utils xterm mesa-utils libgl1-mesa-dri \
    network-manager python3-dbus wpasupplicant wireless-regdb openssh-server nftables pulseaudio alsa-utils sudo \
    squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin grub2-common fdisk e2fsprogs \
    mtools dosfstools curl ca-certificates weston zstd \
    libinput-tools evtest /tmp/surface-kernel.deb /tmp/iptsd.deb
rm /tmp/surface-kernel.deb /tmp/iptsd.deb

# Keep host access opt-in and generate unique keys on first use.
systemctl disable ssh.service ssh.socket
rm -f /etc/ssh/ssh_host_*_key{,.pub}
chmod 0755 /etc/NetworkManager/dispatcher.d/90-sailfish-ip

install -m 0644 /tmp/casper-live.conf /etc/casper.conf

systemctl enable sailfish-live.service sailfish-install.service NetworkManager.service systemd-networkd.service \
    systemd-resolved.service sailfish-dns.path sailfish-ssh.socket sfos-wifi.socket
systemctl set-default graphical.target
systemctl mask systemd-networkd-wait-online.service NetworkManager-wait-online.service \
    casper-md5check.service

mkdir -p /etc/systemd/system/serial-getty@ttyS0.service.d
cat > /etc/systemd/system/serial-getty@ttyS0.service.d/live.conf <<'EOF'
[Service]
ExecStart=
ExecStart=-/sbin/agetty --autologin live --noclear --keep-baud 115200,57600,38400,9600 - $TERM
EOF

chmod 0600 /etc/netplan/01-live.yaml
chmod 0755 /usr/local/bin/sailfish-session
chmod 0755 /usr/local/sbin/sailfish-install
chmod 0755 /usr/local/bin/sailfish-ssh-proxy
chmod 0755 /usr/share/initramfs-tools/scripts/casper-bottom/90-sailfish-persistence
printf 'sailfish-live\n' > /etc/hostname
printf '127.0.0.1 localhost\n127.0.1.1 sailfish-live\n::1 localhost ip6-localhost\n' > /etc/hosts
printf 'Sailfish OS Live on Ubuntu Base\nUbuntu console login: live (blank password, press Enter)\nKernel: \\r    Return to graphics: Ctrl+Alt+F7\n\n' > /etc/issue

dpkg-query -W -f='${Package}\t${Version}\t${Architecture}\n' > /etc/ubuntu-live-packages.tsv
grub-script-check /tmp/live-grub.cfg
test -x /usr/sbin/wpa_supplicant
python3 -c "import dbus"
test -s /usr/lib/firmware/mrvl/pcie8897_uapsta.bin*
test -s /usr/lib/udev/rules.d/50-iptsd.rules
test -s /usr/lib/systemd/system/iptsd@.service
for flavor in generic surface; do
    kernel=$(printf '%s\n' /boot/vmlinuz-*-"$flavor" | sort -V | tail -1)
    version=${kernel#/boot/vmlinuz-}
    test -s "$kernel"
    depmod -a "$version"
    for driver in hid_multitouch i2c_hid_acpi usbhid mwifiex mwifiex_pcie; do
        modinfo -k "$version" "$driver" >/dev/null
    done
    if [[ $flavor == surface ]]; then
        modinfo -k "$version" mei_me >/dev/null
        modinfo -k "$version" ipts >/dev/null
        grep -qx CONFIG_IA32_EMULATION=y "/boot/config-$version"
    fi
    # -u -k all skips kernels that have no initrd yet.
    initrd=/boot/initrd.img-$version
    if [[ -s $initrd ]]; then
        update-initramfs -u -k "$version"
    else
        update-initramfs -c -k "$version"
    fi
    test -s "$initrd"
    contents=$(lsinitramfs "$initrd")
    grep -Fxq scripts/casper <<< "$contents"
    if [[ $flavor == surface ]]; then
        for module in mei mei-me ipts; do
            grep -Eq "/$module[.]ko([.](xz|gz|zst))?$" <<< "$contents"
        done
    fi
done
rm -f /usr/sbin/policy-rc.d /etc/machine-id /var/lib/dbus/machine-id
touch /etc/machine-id
rm -f /etc/resolv.conf
ln -s /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf
rm -f /var/lib/systemd/random-seed
