
# Worker Nodes hinzufügen

In diesem Kapitel wird der Prozess zum Hinzufügen von Worker Nodes auf Power (via HMC) beschrieben. 
Dabei ist dieser Teil unabhängig davon, ob die Knoten zu einem reinen Power Cluster oder zu einem Multi-Architecture-Cluster hinzugefügt werden sollen.
Die Strukturen dieser Anleitung (wie z.B. der tftp Server) werden allerdings weiterhin verwendet.


## Notwendige Informationen, Zugänge und Freigaben (zur Vorbereitung)

Hier finden sich zusammengefasst alle Dateien, Informationen und Freigaben, die benötigt werden, bevor eine Installation durchgeführt werden kann. Diese müssen z.T. in das abgeschottete Netzwerk eingebracht werden.

### Systeminformationen

- Die IP & MAC Addresse der neuen LAPR
- SSH-Zugang zur HMC
- SSH-Zugang zur Bastion Node
- IP-Adresse des Netzwerkgateways (meist die Subnetz-Addresse mit .1 am Ende)
- IP-Adresse der Bastion Node
- IP-Adresse des lokalen DNS-Servers (des Clusters)


### Aus dem Internet

- [Das `oc` Tool](#oc)
- Die RHCOS ISO (korrekte Version. [Downloadlink Siehe Unterkapitel zur Vorbereitung](#installationsdateien))
- ODER statt der ISO bei bekannter RHCOS-Version: [Die hier bereitgestellten RHCOS .img Dateien von RedHat](https://mirror.openshift.com/pub/openshift-v4/ppc64le/dependencies/rhcos/), Namentlich:
  - `rhcos-<<VERSION>>-ppc64le-live-kernel-ppcle64`
  - `rhcos-<<VERSION>>-ppc64le-live-initramfs.ppcle64.img`
  - `rhcos-<<VERSION>>-ppc64le-live-rootfs.ppcle64.img`

Die RHCOS Version kann durch über die Clusterversion abgeleitet werden, indem immer die näheste gleiche oder kleinere RHCOS Version Nummer genommen wird, oder [wie hier beschrieben](https://access.redhat.com/solutions/3787021) über die Nodes herausgefunden werden.

Cluster Version herausfinden: `oc get clusterversion`

### Netzwerk-Konfiguration

In dieser Anleitung gehen wir davon aus, dass alle Services, die nicht teil des Clusters sind gebündelt auf einer Bastion-Node laufen. Sollten diese verteilt werden müssen die Portfreigaben entsprechend zwischen der Node, die den Service betreibt und dem unten gennanten weiteren LPARs erfolgen.

Die neue Worker-LPAR benötigt Zugriff auf:

- Bation HTTP Server (Standard Port `8080`)
- Bastion HAProxy (Ports `80`, `443`, `6443`, `22623`, Plus weitere Ports eigener Anwendungen wenn notwendig)
- Bastion TFTP Server (Port `69`)
- Bastion DHCP Server (Port `67`)

Die Worker-LPAR muss zudem Zugriff auf alle Cluster Knoten bekommen und anderen Knoten Zugang gewähren. Insbesondere auf Ports:

-  `9000-9999`
- `30000-32767`
- `49152-65535`

Daher sollten die Cluster LPARs idealerweise alle im selben VLAN liegen und frei miteinenander kommunizieren können.

Die genaue Port-Verwendung einiger fester Ports kann hier eingesehen werden:

[https://docs.redhat.com/en/documentation/openshift_container_platform/4.16/html-single/installation_configuration/index#network-flow-matrix_configuring-firewall](https://docs.redhat.com/en/documentation/openshift_container_platform/4.16/html-single/installation_configuration/index#network-flow-matrix_configuring-firewall)


## Vorbereitung

### Installationsdateien

Zur Installation eines zusätzlichen Worker-Knotens müssen die gelichen Dateien wir bei der Ursprünglichen Installation bereitgestellt werden. 

Dies sind:

- Das zur Cluster Version passende RHCOS Image (.img)
- Das Root-Dateisystem (rootfs.img) des RHCOS
- Das Initiale RAM-Dateisystem (initramfs.img) des RHCOS
- Die Worker Ignition-Datein (worker.ign) für das zugehörige Cluster
- Die `boot-from-sda` Ignition-Datei

Sollten diese Dateien nicht mehr bzw. nicht für das Ziel-Cluster auf der Bastion-Node zur verfügung stellen können diese auch über das bestehende Cluster bezogen werden.


1. Worker Ignition Datei:

Die Ignition Datei kann von der Cluster CLI mit folgendem Befehl generiert werden

```sh
oc extract -n openshift-machine-api secret/worker-user-data-managed --keys=userData --to=- > worker.ign
```

Diese Ignition Datei muss auf dem HTTP Server neben der bereits durch das Ansible Script erzeugten `boot-from-sda.ign` Datei abgelegt werden. Auf einer Bastion-Node mit `httpd` wäre das unter `/var/www/html/`. Idealerweise bündeln wir alle DAteien für eine Version an Nodes (rhcos/Cluster) in einen Ordner:

```sh
mkdir /var/www/html/new-worker
cp ./worker.ign /var/www/html/new-worker
```

Da die `boot-from-sda.ign` Datei für alle Knoten gleich ist, gehen wir davon aus, dass diese im Hauptordner des Servers (`/var/www/html`) liegt.


2. Betriebssystem Dateien:

Alle Dateien, die das Betriebsystem ausmachen (zum Booten benötigt werden), können aus der ISO Datei, welche für andere Installationsmethoden unverändert verwendet werden kann, extrahiert werden.

Dazu muss erst die richtige ISO Datei heruntergeladen werden. Die URL für diese wird auch aus dem Cluster ausgelesen:

```sh
RHCOS_VHD_ORIGIN_URL=$(oc -n openshift-machine-config-operator get configmap/coreos-bootimages -o jsonpath='{.data.stream}' | jq -r '.architectures.ppc64le.\
artifacts.metal.formats.iso.disk.location')
echo $RHCOS_VHD_ORIGIN_URL
```

Von dieser URL kann direkt ein Download erfolgen. Anschließend muss die ISO-Datei in einen lokalen Ordner gemounted werden:

```sh
wget $RHCOS_VHD_ORIGIN_URL -O rhcos.iso
mkdir ./isomount
mount -o loop ./rhcos.iso $PWD/isomount
# NOTE: Mount ist Readonly.
```

In der Iso befindet sich der Ordner `/images/pxeboot`. In diesem befinden sich alle drei benötigten Dateien: Das RHCOS Image (elf) als `vmlinuz`, das initramfs als `initrd.img` und das Root-Dateisystem als `rootfs.img`. Diese drei Dateien werden in ein neues Verzeichnis unseres bereits bestehenden tftpboot Servers kopiert:

```sh
mkdir /var/lib/tftpboot/new-worker/
cp isomount/images/pxeboot/vmlinuz /var/lib/tftpboot/new-worker/rhcos-live-kernel
cp isomount/images/pxeboot/rootfs.img /var/lib/tftpboot/new-worker/rhcos-live-rootfs.img
cp isomount/images/pxeboot/initrd /var/lib/tftpboot/new-worker/rhcos-initramfs.img
```

Ist die RHCOS Version bekannt, so kann auch leicht verifiziert werden, dass diese im ISO vorgefundenen Dateien korrekt sind, indem von allen Dateien mittels `sha256sum <FILENAME>` der Hash-Wert berechnet und mit den Werten aus der `sha256sum.txt` des [jeweiligen online verfügbaren RHCOS Versions-Ordner](https://mirror.openshift.com/pub/openshift-v4/ppc64le/dependencies/rhcos/) verglichen wird.

Um sicher zu gehen, dass auch alle Änderungen bekannt sind, kann `tftp` anschließend neu gestartet werden:

```sh
sudo systemctl restart tftp.service
sudo systemctl status tftp.service
```

Aus der ISO wird nichts weiter benötigt, so dass auch der Mount wieder aufgelöst werden kann:

```sh
umount isomount
rmdir isomount
```


> Hinweis:
> Ein Initial RAM-FS (initramfs) ist eigentlich ein anderes / neueres Format als eine Initial RAM Disk (initrd). Beim Download von RedHat handelt es sich aber um die gleiche Datei, die auch in der ISO als initrd.img abgelegt wurde (siehe Hash-wert Vergleich).


### TFTPBoot & DHCP Konfigurieren

Damit die LPAR erfolgreich einen Netboot durchführen kann, muss diese ihre vorgesehene IP-Adresse von dem auf der Bastion laufenden DHCP-Server mitgeteilt bekommen und anschließend einen für sie passenden Eintrag in der TFTP-Boot `grub.cfg` Datei vorfinden um darüber zu booten. 
In den Grub-Eintrag werden auch alle Pfade zu den gerade eben abgelegten Dateien angegeben, damit diese geladen werden können.

#### DHCPD

Auf der Bastion Node liegt die Konfigurations-Datei für den `dhcpd` Server unter `/etc/dhcpd.conf`.
In diesem muss folgender Block (mit den jeweiligen Ersetzungen) ergänzt werden. 
Wurde vorher das Cluster wie in dieser Anleitung beschrieben via Ansible installiert, gibt es bereits einige Blöcke, die kopiert und angepasst werden können.
Da wir hier jedoch manuell diesen erstellen, sollten die Blöcke mit `# ANSIBLE MANAGED BLOCK ...` nicht mit kopiert werden.

```ini
host {{ HOSTNAME OF THE NEW LPAR/WORKER }} {
    hardware ethernet {{ NEW LPAR MAC ADDRESS }};
    fixed-address {{ NEW LPAR IP }};
    option host-name "{{ HOSTNAME OF THE NEW LPAR }}";
    allow booting;
}
```

#### TFTP-Boot / GRUB

Beim Booten der LPAR fragt diese nach der Anfrage an DHCP den dort publizierten tftp server an (Siehe `subnet > file` Option in der DHCPD Konfiguration). Auf diesem liegt eine generelle `grub.cfg` Datei für alle Nodes, in unserem Fall zu finden unter `/var/lib/tftp/boot/grub2/grub.cfg`.
Dort muss ebenfalls ein Eintrag explizit für den Knoten hinzugefügt werden. In diesem Eintrag werden fast alle LPAR/System Infromationen aus [dem Kapitel zu notwendigen Informationen](#notwendige-informationen-zugänge-und-freigaben-zur-vorbereitung) als `LPAR_*` Variablen sowie die Namen der Ordner auf dem HTTP und TFTP-Server benötigt (Serverpfade).

Dabei sind die Ordner/URLS folgenden Variablen zur Vereinfachung zugeordnet:

- `KERNEL_FILE`: Der relative Pfad des Kernals ab dem TFTP-Boot Ordner (here: `/var/lib/tftpboot/new-worker/rhcos-live-kernel` => `KERNEL_FILE=new-worker/rhcos-live-kernel`)
- `INITRAMFS`: Der relative Pfad des Initial RAM Filesystem ab dem TFTP-Boot Ordner (`new-worker/rhcos-initramfs.img`)
- `ROOTFSURL`: Die URL des Root Dateisystems auf dem HTTP Server (`http://{{ BASTION_IP }}:8080/new-worker/rhcos-live-rootfs.img`)
- `WORKER_IGN_URL`: Die URL der vom Cluster ausgegebenem Worker-Ignition Datei auf dem HTTPD-Server (hier: `http://{{ BASTION_IP }}:8080/new-worker/worker.ign`)
- `SDA_IGN_URL`:  Die URL der allgemeinen SDA Boot Ignition Datei auf dem HTTPD-Server (hier: `http://{{ BASTION_IP }}:8080/boot-from-sda.ign`)

Alle Variablen in `{{` und `}}` müssen dabei inklusive der Klammern ersetzt werden:

```sh
if [ ${net_default_mac} == {{ LPAR_MAC }}]; then
    # NOTE: Die MAC Adresse muss zwingend klein geschrieben werden!!!
    default=0
    allback=1
    timeout=1
    menuentry "{{ LPAR_HOSTNAME }}" {
        echo "Loading kernel ...."
        linux {{ KERNEL_FILE }} ip={{ LPAR_IP }}::{{ LPAR_GATEWAY }}:{{ LPAR_NETMASK }}:{{ LPAR_HOSTNAME }}:insteth0:none nameserver={{ LPAR_DNS }} ifname=insteth0:{{ LPAR_MAC }} nameserver=rd.neednet=1 coreos.inst=yes coreos.inst.install_dev=/dev/sda ignition.platform.id=metal ignition.firstboot coreos.live.rootfs_url={{ ROOTFS_URL }} coreos.inst.ignition_url={{ WORKER_IGN_URL }} ignition.config.url={{ SDA_IGN_URL }}
        echo "Loading initrd..."
        initrd {{ INITRAMFS }}
        # NOTE: Die 2 Doppelpunkte hinter {{ LPAR_IP }} sind korrekt.
    }
fi
```

Wenn alle Pfade/URLs exakt gleich zu dieser Dokumentation sind und wir Annehmen, dass die LPAR mit dem Hostnamen `"new-worker"` die MAC Addresse `aa:bb:cc:dd:ee:ff` hat, unter der IP `192.168.20.3` laufen soll, die Bastion LPAR unter `192.168.20.2` erreichbar ist, dort auch der DNS-Server läuft und die `.1` das Gateway darstellt, ergibt sich daraus folgender Eintrag:

```sh
if [ ${net_default_mac} == aa:bb:cc:dd:ee:ff]; then
    default=0
    allback=1
    timeout=1
    menuentry "new-worker" {
        echo "Loading kernel ...."
        linux new-worker/rhcos-live-kernel ip=192.168.20.3::192.168.20.1:255.255.255.0:new-worker:insteth0:none nameserver=192.168.20.2 ifname=insteth0:aa:bb:cc:ee:ff nameserver=rd.neednet=1 coreos.inst=yes coreos.inst.install_dev=/dev/sda ignition.platform.id=metal ignition.firstboot coreos.live.rootfs_url=http://192.168.20.2:8080/new-worker/rhcos-rootfs.img coreos.inst.ignition_url=http://192.168.20.2:8080/new-worker/worker.ign ignition.config.url=http://192.168.20.2:8080/boot-from-sda.ign
        echo "Loading initrd..."
        initrd new-worker/rhcos-initramfs.img
    }
fi
```

## Installation

% TODO: Wenn installation erfolgreich war abschließen.


## Cluster-Anbindung

