
# Bastion Node

## httpd Server

## Load balancer (haproxy)

- TODO: Note on distributed proxies (on multiple RZs)

## bootp server (dhcpd)

## Mirror Registry (miniquay)

In diesem Schritt wird eine mirror registry installiert (hier eine redhat miniquay) und anschließend werden dort hin die notwendigen images gespiegelt. 

### Miniquay

#### Voraussetzungen

#### Installation

#### Nachbereitung: SSL

Wurden in Installationsschrit keine eigenen generierten SSL-Zertifikate angegeben, werden diese von der miniquay erstellt.
Diese

#### Hilfreieche Links/Tipps



### Images für auflisten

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



