#!/usr/bin/env bash
set -euo pipefail

src="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if [[ ${1:-} == --help ]]; then
    echo "Usage: sudo bash build.sh NEW_BUILD_DIRECTORY"
    exit 0
fi
[[ $# == 1 ]] || { echo "Usage: sudo bash build.sh NEW_BUILD_DIRECTORY" >&2; exit 2; }
[[ $EUID == 0 ]] || { echo "Run inside a Debian 13 VM as root." >&2; exit 2; }
for cmd in lb xorriso; do
    command -v "$cmd" >/dev/null || { echo "Missing command: $cmd" >&2; exit 2; }
done
mkdir -- "$1"
cd -- "$1"
lb config --distribution trixie --architectures amd64 --binary-image iso-hybrid \
    --archive-areas 'main non-free-firmware' --debian-installer none --firmware-chroot true

root=config/includes.chroot
install -Dm0644 "$src/profile/chromium.json" "$root/etc/chromium/policies/managed/hl2-kiosk.json"
install -Dm0644 "$src/profile/greetd.toml" "$root/etc/greetd/config.toml"
install -Dm0644 "$src/profile/20-wired.network" "$root/etc/systemd/network/20-wired.network"
install -Dm0755 "$src/profile/zz-kiosk-https" "$root/etc/initramfs-tools/hooks/zz-kiosk-https"
install -Dm0755 "$src/profile/hl2-kiosk" "$root/usr/local/bin/hl2-kiosk"
install -Dm0755 "$src/profile/setup.hook.chroot" config/hooks/live/0999-hl2-setup.hook.chroot
mkdir -p config/package-lists
cat > config/package-lists/kiosk.list.chroot <<'LIST'
cage
chromium
chromium-sandbox
greetd
dbus-user-session
libpam-systemd
systemd-resolved
pipewire-audio
libgl1-mesa-dri
mesa-vulkan-drivers
ca-certificates
wget
fonts-liberation
LIST

lb build
mkdir stage publish
xorriso -osirrox on -indev live-image-amd64.hybrid.iso -extract /live "$PWD/stage/live"
pick() {
    local pattern="$1" matches
    mapfile -t matches < <(find stage/live -maxdepth 1 -type f -name "$pattern" | sort)
    (( ${#matches[@]} == 1 )) || { echo "Expected exactly one $pattern in /live" >&2; exit 1; }
    printf '%s\n' "${matches[0]}"
}
install -m0644 "$(pick 'vmlinuz*')" publish/vmlinuz
install -m0644 "$(pick 'initrd*')" publish/initrd.img
install -m0644 "$(pick 'filesystem.squashfs')" publish/filesystem.squashfs
install -m0644 "$src/kiosk.ipxe" publish/kiosk.ipxe
printf 'Boot files: %s/publish\n' "$PWD"
