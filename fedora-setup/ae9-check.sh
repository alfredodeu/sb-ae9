#!/usr/bin/env bash
# Schnellprüfung Sound Blaster AE-9 (ohne sudo).  Aufruf:  bash ae9-check.sh
ok=0
g(){ printf '  \e[32mOK\e[0m    %s\n' "$1"; }
b(){ printf '  \e[31mFEHLER\e[0m %s\n' "$1"; ok=1; }
k=$(uname -r)
echo "AE-9 Prüfung – Kernel $k"

grep -qw iommu=pt /proc/cmdline && g "Kernelparameter iommu=pt aktiv" || b "iommu=pt fehlt (siehe Anleitung, Fall 4)"

[ -d "/lib/modules/$k/build" ] && g "Kernel-Header für $k vorhanden" || b "kernel-devel für $k fehlt (Fall 1)"

if dkms status sb-ae9 2>/dev/null | grep -q "$k.*installed"; then g "DKMS-Modul sb-ae9 für $k gebaut"
else b "DKMS-Modul sb-ae9 für $k NICHT gebaut (Fall 1)"; fi

p=$(modinfo -n snd_hda_codec_ca0132 2>/dev/null)
case "$p" in */updates/*|*/extra/*) g "Treiber-Ersatz wird verwendet ($p)";; *) b "Original-Treiber statt sb-ae9 ($p) (Fall 1)";; esac

lsmod | grep -q '^snd_hda_codec_ca0132' && g "Treiber geladen" || b "Treiber nicht geladen"

[ -f /lib/firmware/ae9-dsp-output-overlay.bin ] && g "Firmware ae9-dsp-output-overlay.bin vorhanden" || b "Firmware fehlt (Fall 3)"

aplay -l 2>/dev/null | grep -q 'Creative' && g "Soundkarte 'Creative' in ALSA sichtbar" || b "Karte nicht in ALSA sichtbar"

wpctl status 2>/dev/null | grep -q 'Sound Blaster AE-9 Output' && g "PipeWire-Ausgang 'Sound Blaster AE-9 Output' vorhanden" || b "PipeWire-Ausgang fehlt (Fall 2)"

for s in ae9-defaults ae9-profile-sync ae9-unmute; do
  systemctl --user is-enabled -q $s.service 2>/dev/null && g "Dienst $s aktiv" || b "Dienst $s nicht aktiviert"
done

echo
[ $ok = 0 ] && echo "Alles in Ordnung." || echo "Es gibt Fehler – siehe ANLEITUNG.md, Abschnitt 'Wenn es nicht mehr geht'."
exit $ok
