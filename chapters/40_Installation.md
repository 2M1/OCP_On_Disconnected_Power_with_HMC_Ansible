
# Installation

## Ansible Installation

### Aufbau der Playbooks

- mögliche reentry tasks

### Variablen definieren

- MAC Adressen müssen klein geschrieben werden! => Sonst kein grub matching mit MAC => kein Boot CoreOS der LPARs 

## Manuelle HMC Intervention

### LPAR net boot mit bootp

## Debuggen des Cluster bootstrap prozesses

### Ignition Datei verifizieren (insb. bei manuellen änderungen)

siehe Verifikations Tool unter [https://github.com/coreos/ignition/releases](https://github.com/coreos/ignition/releases).

### cluster-LPAR Logs auslesen

Am hilfreichsten ist es häufig die Logs der Installation selber auszulesen. Sind die LPARs also aufgebaut und können starten, besteht die Möglichkeit sich per auf SSH das installierte/zu installierende CoreOS zu verbinden.

Dazu ist allerdings ein ssh-key erforderlich (passwordless login). Diesen erstellt das Ansiblescript im playbook `playbook_ocp_preperation.yml` vor dem zusammensetzen der `install-config.yaml`. Das erstellte ssh Schlüsselpaar wird anschließend im `OCP_DATA/<CLUSTERNAME>/` als `ocp-rsa` und `ocp-rsa.pub` abgelegt.
Der public key wird zur Authentifikation dem Installer mitgegeben, welcher diesen in die Ignition-files schreibt um die `~/.ssh/authorized_keys` Datei vor dem ersten Start mit diesem zu befüllen.

Ist der Schlüssel lokalisiert kann sich einfach an der jeweiligen LPAR mit diesem an den Nutzer `core` angemeldet werden:

```sh
ssh -i <ANSIBLEDIR>/OCP_DATA/<CLUSTERNAME>/rsa core@<LPARHostnameOrIP>
```

Auf dem Host kann dann mit dem Kommando `journalctl` ohne Angabe einer spezifischen Unit o.ä. die Installation verfolgt werden. Dazu eignen sich die Flags `-f -x -e` besonders gut um ab dem aktuellsten Logeintrag alle kommenden zu verfolgen (mit Zusatzerklärungen durch `-x`):

Sollen keine anderen logs gelesen werden, so kann dies auch in einen SSH Aufruf kombiniert werden:
```sh
ssh -i <ANSIBLEDIR>/OCP_DATA/<CLUSTERNAME>/rsa core@<LPARHostnameOrIP> journalctl -fxe
```


TODO: lookup under which user 



### Lesen/Verifizieren der Ignition-Dateien

Die Ignition-Dateien: `bootstrap.ign`, `worker.ign` und `master.ign`


## Installation beobachten & verifizieren

- CSRs akzeptieren (manuelle Installation)

## NTP Server konfigurieren / Änderungen am CoreOS vornehmen


