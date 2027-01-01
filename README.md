# Kazeta + GCompris: Lerncomputer zum Einstecken

[![CI](https://github.com/jjochum-code/kazeta-gcompris/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/jjochum-code/kazeta-gcompris/actions/workflows/ci.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/jjochum-code/kazeta-gcompris/badge)](https://scorecard.dev/viewer/?uri=github.com/jjochum-code/kazeta-gcompris)

Ein USB-Stick, der jeden halbwegs aktuellen PC in eine **Lernkonsole für Kinder** verwandelt:
einstecken, vom Stick starten, und nach wenigen Sekunden läuft
[GCompris](https://gcompris.net) im Vollbild, auf Deutsch, ohne Desktop, ohne Internet und ohne
dass etwas auf der Festplatte des Rechners verändert wird.

Das System darunter ist [KazetaOS](https://kazeta.org), ein Linux, das sich wie eine
Spielkonsole aus den 90ern verhält: Spiele stecken als „Cartridge“ auf einem Datenträger und
starten beim Einschalten sofort. Hier läuft Kazeta selbst vom Stick, und GCompris liegt als
Cartridge auf einer zweiten Partition desselben Sticks.

**→ [In 2 Schritten zum eigenen Lernstick](#so-kommt-das-system-auf-deinen-stick)**

![GCompris-Hauptmenü](screenshots/gcompris-hauptmenue.png)

## Wofür ist das gut?

- **Für Kinder von 2 bis 10 Jahren:** GCompris enthält über 190 Lernspiele, unter anderem
  Zählen, Rechnen, Lesen, Buchstaben, Uhrzeit, Geografie, Logik, Malen, Musik und den Umgang
  mit Maus und Tastatur.
- **Ablenkungsfrei und sicher:** Es gibt keinen Browser, keinen App-Store, keine Werbung,
  kein WLAN und keine Konten. Internet wird nicht gebraucht (nur mit eingestecktem
  Netzwerkkabel verbindet sich Kazeta von selbst mit dem Netz). Das Kind kann das System nicht „kaputtklicken“, weil
  Kazeta schreibgeschützt ist.
- **Ohne Installation:** Ein alter Laptop, ein Mini-PC oder der Familienrechner wird nur
  vom Stick gestartet. Die eingebaute Festplatte bleibt unberührt, und ohne Stick startet
  der Rechner wie gewohnt.
- **Für Kita, Grundschule und Nachhilfe:** Mehrere Sticks lassen sich mit demselben Image
  beschreiben, jeder Stick ist ein vollständiger Lernplatz.
- **Wartungsfrei:** Es gibt keine Updates, die etwas ändern könnten. Das System startet
  in fünf Jahren genauso wie heute.

![GCompris: Zählen mit der Schildkröte](screenshots/gcompris-zaehlen.png)

## Was steckt drin?

| Bestandteil | Version | Lizenz |
|---|---|---|
| [KazetaOS](https://github.com/kazetaos/kazeta) | 2026.0 | MIT (Basis: Arch Linux) |
| [GCompris](https://invent.kde.org/education/gcompris) (Linux 64 Bit) | 26.2 | GPL-3.0-or-later |
| [Kazeta-Linux-Runtime](https://github.com/kazetaos/kazeta/wiki/Runtimes) (umu + Steam Runtime „Sniper“) | 1.0 | siehe Upstream |

GCompris startet mit `--fullscreen` und deutscher Sprache (siehe [`cart/cart.kzi`](cart/cart.kzi)).

## So kommt das System auf deinen Stick

Du brauchst nur einen **USB-Stick mit mindestens 32 GB** und das kostenlose Programm
**balenaEtcher**. Alles, was auf dem Stick ist, wird dabei gelöscht.

### Schritt 1: Herunterladen

Öffne die Seite [**Download (Release v1.1)**](https://github.com/jjochum-code/kazeta-gcompris/releases/latest)
und lade unten bei „Assets“ die Datei **`kazeta-gcompris.img.xz`** (etwa 1,5 GB) herunter.

### Schritt 2: Mit balenaEtcher auf den Stick schreiben

1. [balenaEtcher](https://etcher.balena.io) herunterladen, installieren und starten.
2. **„Flash from file“** klicken und `kazeta-gcompris.img.xz` auswählen. Entpacken ist
   nicht nötig, das erledigt Etcher selbst.
3. **„Select target“** klicken und den USB-Stick auswählen. Achte genau auf Name und Größe,
   damit du nicht versehentlich eine andere Festplatte erwischst.
4. **„Flash!“** klicken und warten (je nach Stick 10 bis 30 Minuten). Etcher prüft am Ende
   selbst, ob alles korrekt geschrieben wurde.

Fertig! Den Stick abziehen und weiter bei [Benutzung](#benutzung).

> **SD-Karte statt USB-Stick?** Auf eine SD-Karte lässt sich das Image genauso schreiben.
> Viele PCs können aber nicht von einer SD-Karte **starten**. Im Zweifel ist ein USB-Stick
> die sichere Wahl. Ein USB-3-Stick ist spürbar schneller, weil das ganze System davon läuft.

<details>
<summary>Für Fortgeschrittene: direkt mit <code>dd</code> unter Linux</summary>

```bash
sha256sum -c SHA256SUMS --ignore-missing
xz -dc kazeta-gcompris.img.xz | sudo dd of=/dev/sdX bs=4M conv=fsync status=progress
```

`/dev/sdX` ist der Stick, vorher mit `lsblk` genau prüfen.
</details>

## Benutzung

1. Stick an einen **ausgeschalteten** PC stecken.
2. Einschalten und sofort mehrmals die Taste für das **Bootmenü** drücken, dann den
   USB-Stick auswählen:

   | Hersteller | Taste |
   |---|---|
   | Lenovo, Dell, Acer, Fujitsu, Toshiba | F12 |
   | HP | F9 (oder Esc, dann F9) |
   | Asus | F8 oder Esc |
   | MSI, Gigabyte | F11 / F12 |
   | Medion | F10 |

3. GCompris startet automatisch im Vollbild.
4. Beendet man GCompris, erscheint der Kazeta-Startbildschirm. Zum **Ausschalten** dort kurz
   auf den Ein-/Ausschalter des PCs drücken. Danach den Stick abziehen, und der PC startet
   beim nächsten Mal wieder ganz normal.

**GCompris aus Versehen beendet?** Den PC aus- und wieder einschalten. Kazeta startet ein
beendetes Spiel erst wieder, wenn die Cartridge neu eingesteckt wurde, und die liegt hier auf
demselben Stick wie das System.

**Der PC startet trotzdem Windows oder meldet einen Fehler?** Dann muss im BIOS/UEFI
(meist F2 oder Entf direkt nach dem Einschalten) **Secure Boot ausgeschaltet** werden.
Das ändert nichts an Windows und lässt sich jederzeit wieder einschalten.

Spielstände und Einstellungen speichert Kazeta auf dem Stick (Partition `frzr_root`, unter
`/var/kazeta/saves`, getrennt nach Profil). Jeder Stick merkt sich also den Fortschritt seines Kindes.

### Voraussetzungen am PC

- 64-Bit-PC (x86_64) mit **UEFI**. Alte BIOS-/Legacy-Rechner werden nicht unterstützt.
- **Secure Boot** und Intel RST im BIOS/UEFI **ausgeschaltet**.
- Mindestens 4 GB RAM.
- Grafik: AMD ab Radeon RX 400 oder Nvidia ab GTX 1600 läuft am besten. Intel-Grafik ab
  etwa 2017 funktioniert in der Regel, ist laut Kazeta aber weniger getestet.
- Ein Bildschirm. Laptops mit zwei Grafikchips (Hybrid-Grafik) werden nicht unterstützt.
- Maus oder Touchscreen. GCompris ist für die Maus gemacht, Gamepads sind optional.

### Von v1.0 umsteigen

Beim Beschreiben mit dem neuen Image wird der Stick komplett gelöscht, **auch die Spielstände**.
Wer v1.0 behalten möchte, muss nichts tun: Die alten Sticks laufen unverändert weiter.

## Aufbau des Sticks

| Partition | Größe | Inhalt |
|---|---|---|
| 1 `frzr_efi` | 1 GiB | Bootloader (systemd-boot) |
| 2 `frzr_root` | 24 GiB | KazetaOS (btrfs, unveränderliches System + Spielstände) |
| 3 `gcompris` | 4 GiB | Cartridge: `cart.kzi`, `icon.png`, `linux-1.0.kzr`, `content/` (GCompris) |

Kazeta hängt beim Start alle Datenträger unter `/run/media` ein, findet dort die
`cart.kzi` und startet das Spiel darin.

## Selbst bauen

Das komplette Image entsteht mit einem Skript direkt aus den offiziellen Downloads, unter Linux
oder in einer Linux-VM und ohne USB-Stick:

```bash
sudo scripts/build-image.sh <ausgabe-verzeichnis>
```

[`build-image.sh`](scripts/build-image.sh) lädt das Kazeta-Systemimage, prüft die SHA256-Summe,
legt die drei Partitionen an und richtet System und Bootloader so ein wie der
Kazeta-Installer. Die Cartridge befüllt [`build-cart.sh`](scripts/build-cart.sh): Es lädt
GCompris und die Runtime, prüft GPG-Signatur und SHA256 und entpackt GCompris, ohne dessen
Installer auszuführen.

Mit `build-cart.sh` allein lässt sich GCompris auch als normale Cartridge auf einer SD-Karte
oder einem zweiten Stick für ein fest installiertes Kazeta anlegen (ext4, ohne casefold und ohne
Leerzeichen im Namen).

Das Image von v1.0 wurde noch mit [`make-image.sh`](scripts/make-image.sh) von einem fertig
installierten Stick abgezogen. Das Skript bleibt für eigene, angepasste Sticks erhalten.

## Bekannte Einschränkungen

- Kazeta ist offiziell für die Installation auf eine interne Festplatte gedacht. Der Betrieb
  direkt vom USB-Stick funktioniert, wird vom Kazeta-Projekt aber nicht offiziell unterstützt.
- Alle aus diesem Image erstellten Sticks haben dieselben Dateisystem- und Partitions-IDs.
  Der Bootloader sucht das System über den Partitionsnamen `frzr_root`. Deshalb nie zwei
  solche Sticks gleichzeitig einstecken, und nicht an einem Rechner booten, auf dem Kazeta
  (oder ChimeraOS) schon intern installiert ist.
- Die Screenshots stammen von genau diesem GCompris-Build, aufgenommen unter Linux im Vollbild.

## Lizenzen und Quellcode

- Die Skripte und Dateien in diesem Repository stehen unter der [MIT-Lizenz](LICENSE).
- **KazetaOS:** MIT, Quellcode unter <https://github.com/kazetaos/kazeta>. Das System
  enthält Pakete aus Arch Linux unter ihren jeweiligen Lizenzen; deren Quellcode ist über
  <https://gitlab.archlinux.org/archlinux/packaging/packages> bzw. das
  [Arch Build System](https://wiki.archlinux.org/title/Arch_Build_System) verfügbar.
- **GCompris:** GPL-3.0-or-later, © KDE / GCompris-Team. Unveränderter offizieller Build;
  Quellcode unter <https://invent.kde.org/education/gcompris> bzw.
  <https://download.kde.org/stable/gcompris/qt/src/>.
- **Kazeta-Linux-Runtime:** unverändert von <https://runtimes.kazeta.org>; enthält
  umu-launcher (GPL-3.0) und die Steam Runtime von Valve.

Dieses Projekt ist nicht mit dem Kazeta- oder dem GCompris-Projekt verbunden. Danke an
Alesh Slovak (Kazeta) und an das GCompris-Team für ihre großartige Arbeit.
