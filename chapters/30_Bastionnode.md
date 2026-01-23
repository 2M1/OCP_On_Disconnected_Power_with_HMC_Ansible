
# Bastion Node

Dieses Kapitel befasst sich mit der Bastion Node. 
In unserer Installation umfasst die Bastion Node alle Services (ausgenommen DNS) 
die für eine OpenShift Installation außerhalb des Clusters zur Verfügung stehen müssen.
In praktischen Umgebungen können diese Services auch auf verschiedene virtuelle Maschienen (VMs) aufgeteilt werden. 

Da diese Installation mit Ansible automatisiert durchgeführt wird, werden einige Services durch dieses Installiert.  Services, die für die vom Script
vorausgesetzt werden oder aufgrund der nicht vorgesehenen/

## httpd Server

Um die Ignitiondateien für die automatische Installation und Anmeldung am Cluster bereitzustellen, wird ein HTTP Server benötigt. 
Das Ansible script installiert dafür HTTPD auf der Bastion Node, startet diesen für den Port `8080` und würde mit 
Internetverbindung alle notwendigen Dateien dorhin herunterladen/kopieren.

Bei der Disconnected Installation müssen wir den Download überspringen und einige Dateien manuell an die richtige Stelle kopieren.
Dafür werden folgende Pfade relevant sein:

Der HTTPD Server stellt standardmäßig den Ordner `/var/www/html/` als Index bereit. Das Ansible Script erstellt dort für das Cluster einen
Unterordner mit dem Clusternamen, um die Installation mehrer Cluster von der gleichen Bastion-Node zu vereinfachen. 
Daher müssen alle bereitzustellenden Dateien nach `/var/www/html/{{ CLUSTERNAME }}` kopiert werden.

## Load balancer (haproxy)



- TODO: Note on distributed proxies (on multiple RZs)

## DHCP Server

## bootp server (dhcpd & tftpboot)

## Mirror Registry (miniquay)

In diesem Schritt wird eine mirror registry installiert (hier eine redhat miniquay) und anschließend werden dort hin die notwendigen images gespiegelt. 

### Miniquay

#### Voraussetzungen

#### Installation

#### Nachbereitung: SSL

Wurden in Installationsschrit keine eigenen generierten SSL-Zertifikate angegeben, werden diese von der miniquay erstellt.
Diese

#### Hilfreieche Links/Tipps



### benötigte Images auflisten

Um Images auf einem dedizierten Registry bereit zu stellen muss eventuell (so auch für Nexus) eine Liste aller notwendigen Images erstellt werden.

Dazu haben wir für jede `image_set_config.yaml` einen Dry-run des `oc mirror` tools durchgeführt:

```sh
oc-mirror --config ./imageset-config-XY.yaml file://outdir --dry-run --v2
```

In dem `outdir` findet sich dann eine Ordnerstruktur exakt wie bei einem normalen `oc mirror` wieder. Dabei sind alle images mit hashes etc. in der `outdir/working-dir/dry-run/mapping.txt` aufgelistet.

Um daraus eine komprimierte Liste zu erstellen, können folgende vi Kommandos in einer Datei gespeichert und auf die `mapping.txt` angewendet werden:

```vimscript
:% normal "g0f@D"
:sort u
:g/=/normal "g0f=D"
:g/localhost/normal "g0dj"
:w! imagelist.txt
:q!
```

Anwendung:

```sh
vi -s commands.vim mapping.txt
# => imagelist.txt im selben working directory
```


## Ansible Konfiguration



