HALF-LIFE 2 BROWSER KIOSK | iPXE build kit

This kit is for a wired x86-64 client that already reaches an iPXE prompt.
It uses Debian Live, Cage and Chromium. It does not install an OS onto the kiosk
client. It is not a finished boot image or an internet-hosted boot URL.

Build in a disposable Debian 13 (amd64) VM with internet and administrative
access; run these commands from the extracted kit folder:
  sudo apt update
  sudo apt install live-build xorriso
  sudo bash build.sh ./hl2-build

Serve only hl2-build/publish on a trusted LAN HTTP server. For a quick local
test, on the HTTP host, using its LAN IPv4 address:
  python3 -m http.server 8080 --bind HOST_IPV4 --directory hl2-build/publish
On iPXE:
  dhcp
  chain http://HOST_IPV4:8080/kiosk.ipxe

HOST_IPV4 is the HTTP host's actual LAN IPv4 address. Allow inbound TCP 8080 on
the trusted LAN if needed. This example does not need router port forwarding.
Allow enough RAM for the compressed image, the live OS and the game; 8 GB is a
reasonable starting point. Use a wired NIC with DHCP available to both boot
stages. Secure Boot compatibility depends on the network boot chain; don't
change firmware settings just to debug without knowing your recovery options.

The browser opens https://lucasigel.com/hl2 as the kiosk user. Cage has no
normal desktop to fall back to, and greetd relaunches the session if it exits.
Chromium policies block general navigation, downloads and developer tools.
Browser updates require rebuilding the image. A physical user can still reboot
or change boot devices unless the PC firmware is separately locked down.

First test on the target PC: confirm the game loads, mouse capture and sound
work, and browser/TTY shortcuts do not reveal another usable application.
GPU acceleration is hardware-dependent. The origin allowance is deliberately
narrow; add only verified game origins if the site needs extra navigation.
Do not expose this unsigned HTTP boot setup to the public internet as-is.

References:
  https://ipxe.org/appnote/debian_live
  https://ipxe.org/cfg/cwduri
  https://live-team.pages.debian.net/live-manual/html/live-manual/the-basics.en.html
  https://manpages.debian.org/trixie/cage/cage.1.en.html
  https://manpages.debian.org/trixie/greetd/greetd.5.en.html

Status: build and physical network boot have not been tested end to end.
