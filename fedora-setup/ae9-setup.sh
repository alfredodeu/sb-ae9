#!/usr/bin/env bash
# Einrichtung Sound Blaster AE-9 unter Fedora 45 / Kernel 7.3 (sb-ae9, lokal auf 7.3.10 portiert).
# Aufruf aus dem normalen Benutzerkonto:   sudo bash ~/src/ae9-setup.sh
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "Bitte mit sudo starten: sudo bash $0"; exit 1; }
usr="${SUDO_USER:-}"; [ -n "$usr" ] && [ "$usr" != root ] || { echo "Mit sudo aus dem normalen Benutzer starten."; exit 1; }
home=$(getent passwd "$usr" | cut -d: -f6)
SRC="$home/src/sb-ae9"

EXE=$(ls -t "$home"/Downloads/AECMDMasterInstaller*.exe "$home"/Download/AECMDMasterInstaller*.exe 2>/dev/null | head -1 || true)
if [ -z "$EXE" ]; then
  echo "Creative-Installer fehlt. Bitte 'Sound Blaster Command' für die AE-9 von"
  echo "https://support.creative.com herunterladen (AECMDMasterInstaller_3.4.92.00.exe)"
  echo "und nach ~/Downloads legen. Danach dieses Skript erneut starten."
  exit 1
fi
echo "Creative-Installer: $EXE"

echo "== 1/3 Pakete =="
dnf install -y dkms alsa-firmware innoextract python3-gobject gtk4 libadwaita

echo "== 2/3 Kernelparameter iommu=pt (AMD-IOMMU, laut README Pflicht) =="
if grep -qw 'iommu=pt' /proc/cmdline || grubby --info=ALL | grep -qw 'iommu=pt'; then
  echo "iommu=pt bereits gesetzt"
else
  grubby --update-kernel=ALL --args="iommu=pt"
  echo "iommu=pt für alle Kernel gesetzt"
fi

echo "== 3/3 Treiber, Firmware, Konfiguration =="
cd "$SRC"
./install.sh --exe "$EXE"

echo
echo "Fertig. Jetzt neu starten. Danach prüfen mit:  sudo dmesg | grep -i 'AE-9'"
