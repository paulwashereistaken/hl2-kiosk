#!/usr/bin/env bash
set -euo pipefail
base="${1:-}"
[[ $base =~ ^https://[a-zA-Z0-9.-]+(:[0-9]+)?(/[a-zA-Z0-9._/-]+)?$ && $base != */ ]] ||
   { echo "Usage: bash render-internet.sh HTTPS_ASSET_DIRECTORY" >&2; exit 2; }
cat <<SCRIPT
#!ipxe
echo Starting the Half-Life 2 kiosk
set asset-base $base
kernel \${asset-base}/vmlinuz initrd=initrd.img boot=live ip=dhcp fetch=\${asset-base}/filesystem.squashfs quiet noeject || goto failed
initrd \${asset-base}/initrd.img || goto failed
boot || goto failed
:failed
echo Kiosk boot failed. Check HTTPS support, DHCP, and the release assets.
exit 1
SCRIPT
