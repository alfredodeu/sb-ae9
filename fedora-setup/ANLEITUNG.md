# Sound Blaster AE-9 unter Fedora – Anleitung

Eingerichtet am 28.12.2026 (Fedora 45, Kernel 7.3.10). Seit diesem Tag kommt der Ton über die AE-9.

## Schnelltest

```
bash ~/Schreibtisch/"AE-9 Soundkarte"/ae9-check.sh
```

Das Skript braucht kein sudo und zeigt zu jedem Fehler, welcher Fall unten weiterhilft.

## Was installiert ist

| Was | Wo |
|---|---|
| Treiber-Quellcode (mit lokaler Anpassung an Kernel 7.3) | `~/src/sb-ae9` (Klon von github.com/DarkNikGr/sb-ae9) |
| Meine Anpassung | Branch `fedora45-kernel7.3` auf github.com/alfredodeu/sb-ae9; als Patch in `Sicherung/` |
| Einrichtungs-Skript | `~/src/ae9-setup.sh` (Kopien in `Sicherung/` und `~/src/sb-ae9/fedora-setup/`) |
| Creative-Installer (enthält die Firmware) | `~/Downloads/AECMDMasterInstaller_3.4.92.00.exe`, **nicht löschen** |
| DKMS-Modul `sb-ae9/0.1.0` | `/usr/src/sb-ae9-0.1.0`, gebaut nach `/lib/modules/<kernel>/extra/` |
| DSP-Firmware | `/lib/firmware/ae9-dsp-output-overlay.bin` |
| Treiber-Optionen | `/etc/modprobe.d/sb-ae9.conf` (Kopie in `Sicherung/`) |
| Kernelparameter | `iommu=pt` (über grubby, für alle Kernel) |
| Bedien-App | `ae9-fx` (App-Menü oder Terminal) |
| Benutzerdienste | `ae9-defaults`, `ae9-profile-sync`, `ae9-unmute` (systemctl --user) |

Aktive Treiber-Optionen: `ae9_acm_poll=1 ae9_capture=1 ae9_mic=1`.
**Nie** `ae9_capture=1` ohne `ae9_mic=1` setzen, sonst friert der Rechner ein.

## Wenn es nicht mehr geht

Zuerst `ae9-check.sh` laufen lassen. Meist liegt es an einem neuen Kernel.

### Fall 1: nach einem Kernel-Update kein Ton (häufigster Fall)

DKMS baut den Treiber bei jedem neuen Kernel automatisch neu. Weil meine Anpassung auf 7.3.10 zugeschnitten ist, kann das bei einem neuen Kernel scheitern.

**Achtung:** Scheitert der Build, lädt der neue Kernel den normalen Fedora-Treiber. Der kann den Rechner mit eingebauter AE-9 hart einfrieren, auch schon beim Booten. Nach einem Kernel-Update deshalb am besten **vor** dem Neustart `dkms status` aufrufen: Für den neuen Kernel muss dort `installed` stehen.

1. Den alten Kernel im Boot-Menü (GRUB) auswählen, dann geht der Ton sofort wieder. Ist der Rechner eingefroren, vorher ganz ausschalten. Den neuen Kernel erst wieder starten, wenn Schritt 4 geklappt hat.
2. Fehler ansehen. `<neuer-kernel>` durch die Version aus `ls /lib/modules` ersetzen, nicht `$(uname -r)` nehmen, denn das ist jetzt der alte Kernel:
   ```
   dkms status
   sudo dkms build sb-ae9/0.1.0 -k <neuer-kernel>
   ```
   Der Build-Log steht unter `/var/lib/dkms/sb-ae9/0.1.0/build/make.log`.
3. Wenn der Build einen Fehler zeigt, muss der Code an den neuen Kernel angepasst werden. Claude Code fragen: „Der AE-9-Treiber baut nicht für Kernel X, bitte anpassen“, und den make.log zeigen.
4. Danach neu installieren. Das Setup-Skript baut nur für den laufenden Kernel und entfernt den Treiber für alle anderen, deshalb den neuen Kernel eigens nachziehen:
   ```
   sudo bash ~/src/ae9-setup.sh
   sudo dkms install sb-ae9/0.1.0 -k <neuer-kernel> --force
   dkms status
   ```
   Erst neu starten, wenn für den neuen Kernel `installed` angezeigt wird.

Gibt es eine neue Version des Treibers bei DarkNikGr, kann man die eigene Anpassung darauf setzen:
```
cd ~/src/sb-ae9
git fetch origin
git rebase origin/main        # bei Konflikten Claude Code fragen
sudo bash ~/src/ae9-setup.sh
git push --force-with-lease alfredodeu fedora45-kernel7.3
```

## Git

- Eigener Fork: https://github.com/alfredodeu/sb-ae9, Branch `fedora45-kernel7.3`
- Original: https://github.com/DarkNikGr/sb-ae9 (Remote `origin`), eigener Fork = Remote `alfredodeu`
- Pull Request an den Entwickler: https://github.com/DarkNikGr/sb-ae9/pull/5 (Branch `kernel-7.3`, nur Treiber-Anpassung). Wird er übernommen, braucht es den eigenen Branch für den Treiber nicht mehr, dann einfach `git rebase origin/main`.
- Der Branch enthält die Kernel-7.3-Anpassung und den Ordner `fedora-setup/` (Anleitung, Setup- und Prüfskript).
- Wenn alles kaputt ist, neu klonen. `-o alfredodeu` und `git remote add` sorgen dafür, dass die Remotes so heißen wie oben:
  ```
  git clone -o alfredodeu -b fedora45-kernel7.3 https://github.com/alfredodeu/sb-ae9 ~/src/sb-ae9
  cd ~/src/sb-ae9
  git remote add origin https://github.com/DarkNikGr/sb-ae9
  git fetch origin
  sudo bash ~/src/sb-ae9/fedora-setup/ae9-setup.sh
  ```
- Nach eigenen Änderungen: `git commit -am "…"` und `git push alfredodeu fedora45-kernel7.3`.

### Fall 2: Treiber läuft, aber kein Ton / falscher Ausgang

- In den Systemeinstellungen unter Ton „Sound Blaster AE-9 Output“ als Ausgabe wählen.
- Am Bedienmodul (ACM) den Lautstärkeknopf mindestens 1,5 Sekunden gedrückt halten, um zwischen Kopfhörer (`-HP-`) und Lautsprecher (`-SP-`) umzuschalten. Kurzer Druck = Stumm (`MUTE`).
- In `ae9-fx` Ausgang und Lautstärke prüfen.
- Dienste neu starten:
  ```
  systemctl --user restart ae9-defaults ae9-unmute ae9-profile-sync wireplumber pipewire
  ```

### Fall 3: Firmware fehlt

```
cd ~/src/sb-ae9
sudo ./install.sh --exe ~/Downloads/AECMDMasterInstaller_3.4.92.00.exe
```
Ist der Installer weg: auf support.creative.com „Sound Blaster Command“ für die AE-9 herunterladen und nach `~/Downloads` legen.

### Fall 4: Rechner friert ein oder Karte wird nicht erkannt

- Prüfen, ob `iommu=pt` gesetzt ist: `cat /proc/cmdline`. Wenn nicht:
  `sudo grubby --update-kernel=ALL --args="iommu=pt"`
- Treiber-Optionen in `/etc/modprobe.d/sb-ae9.conf` mit `Sicherung/modprobe-sb-ae9.conf` vergleichen.

### Notfall: Treiber ganz entfernen

**Achtung:** Der normale Fedora-Treiber kann den Rechner mit eingebauter AE-9 hart einfrieren, auch schon beim Booten. Nach dem Entfernen deshalb nicht einfach neu starten.

```
cd ~/src/sb-ae9
sudo ./uninstall.sh
```

Danach eine der beiden Möglichkeiten:

- **Karte ausbauen:** Rechner herunterfahren, vom Strom trennen und die AE-9 ausbauen. Anderer Ton (Mainboard, HDMI) läuft dann normal weiter.
- **Karte bleibt drin:** vor dem Neustart den HDA-Treiber sperren. Das schaltet auch den Ton von Mainboard und HDMI ab, sofern er über `snd_hda_intel` läuft:
  ```
  sudo grubby --update-kernel=ALL --args="module_blacklist=snd_hda_intel"
  ```
  Vor einer neuen Installation des AE-9-Treibers oder nach dem Ausbau der Karte wieder aufheben:
  ```
  sudo grubby --update-kernel=ALL --remove-args="module_blacklist=snd_hda_intel"
  ```

Friert der Rechner schon beim Booten ein: im GRUB-Menü `e` drücken, an die Zeile mit `linux` hinten `module_blacklist=snd_hda_intel` anhängen und mit Strg+X starten. Das gilt nur für diesen einen Start.

## Diagnose für Fehlerberichte

```
cd ~/src/sb-ae9
tools/ae9-selftest.sh --quick      # Selbsttest (spielt kurz Testtöne)
sudo tools/collect-report.sh       # Bericht für ein GitHub-Issue, ohne persönliche Daten
sudo dmesg | grep -i 'AE-9'        # Kernel-Meldungen des Treibers
```
