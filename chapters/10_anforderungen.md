
# Voraussetzungen

In diesem Kapitel werden Softwarecomponenten, CLI-Tools und andere Abhängigkeiten vorgestellt, sowie deren Quelle und Installation/vorbereitungen dargelegt. Am einfachsten werden diese Komponenten zusammengesammelt und dann in einem Durchgang in das disconnected Environment gebracht.

## Netzwerk Aufbau

Um vorab alle notwendigen Ports/Netzwerkverbindungen einrichten zu können (VLANs, etc.) ist hier eine Liste mit allen Ports/Verbindungen die für die Installation der Abhängigkeiten und des Clusters selber notwendig sind. 
Dies beinhaltet natürlich noch keine nicht-http Ports, die für spezifische Anwendungen auf dem Cluster benötigt werden.

TODO: Liste

Weiterhin baut das Cluster zwei große interne Overlaynetworks auf: Das Servicenetwork und das Clusternetwork. Dafür müssen 2 IP-Adressbereiche gestellt werden. Diese sollten aus [privaten IP-Adressen]() bestehen und in diesen sollten sich keine anderen LPARs/VMs oder ähnliches befinden.

Aufgrund des hohen Bedarfs an Adressen, wird für das Clusternetwork typischerweise eine 14 Bit Netzmaske verwendet (Standard Netzwerk ist `10.128.0.0/14`) und für das Servicenetwork eine 16 Bit Maske. Diese sollten im Idealfall auch nicht zu nahe aneinander liegen, da bei Bedarf die Netzwerke des Clusters nur vergrößert werden können.

Zur [leichteren Kalkulation gibt es diesen Calculator von redhat](https://access.redhat.com/labs/ocpnc/). Damit können die Anzahl an möglichen Pods und Nodes berechnet, sowie mögliche Konfilkte bei der Netzauswahl angezeigt werden.

TODO: zusammenlegen / genaure abgrenzen zu [#netzwerk](#netzwerk)

## CLI-Tools Cluster-installation und Cluster-management

Um die eigentliche Cluster-Installation durchzuführen muss eigentlich nur dass `oc-install` tool aufgerufen werden. Die eigentliche Schwierigkeit besteht dadrin, alle LPARS aufzusetzen und die Voraussetzungen für eine erfolgreiche Installation bereitzustellen.
 
### oc

Das `oc` CLI tool ist das offizielle Redhat Tool um mit dem fertigen/laufenden Cluster zu interagieren.

Eine für ppc64le kompilierte Binary gibt es abhängig von der zu installierenden Openshift Version (inklusive minor) hier zum Download:
[https://mirror.openshift.com/pub/openshift-v4/ppc64le/clients/ocp/<VERSION>/](https://mirror.openshift.com/pub/openshift-v4/ppc64le/clients/ocp/)

Für die hier installierte Version `4.16.46` wäre dies also:
[https://mirror.openshift.com/pub/openshift-v4/ppc64le/clients/ocp/4.16.46/](https://mirror.openshift.com/pub/openshift-v4/ppc64le/clients/ocp/4.16.46/)

Hinter der obenstehenden URL verbirgt sich ein ganzes Verzeichniss mit verschiedensten Versionen der client CLI-Tools. Wichtig ist hierbei neben der richtigen Clusterversion auch die richtige Version (Platform) für die Binaries auszuwählen. Andernfalls laufen diese nicht auf der BastionNode.

Für das `oc` Kommando wird die `openshift-client-linux-<CLUSTERVERSION>.tar.gz` benötigt. Diese hat keinen Platformsuffix, da dieser bereits als Standardwert über die URL mit abgeblidet wird. Soll jedoch ein ppc64le Cluster von z.B. einem x86_64 Host verwaltet werden, so kann der dementsprechende Suffix (in dem Fall dann `-amd64`) des Clients verwendet werden. Allerdings ist gerade das `oc` Kommando nicht von der Clusterplatform abhängig, da es im Hintergrund nur vom Cluster bereitgestellte HTTP(S) APIs aufruft (siehe die `app-int` Route im [Kapitel zu DNS](#dns))

### oc-install

Entscheident für die Installation ist das  `oc-install` Kommando. Mit diesem wird die Installationskonfiguration verarbeitet und die Cluster-Installation angestoßen.

Auch dieses gibt 


### oc-mirror

`oc-mirror` ist ein Plugin für das `oc` Tool, welches ebenfalls als standalone executable verwendet werden kann. Es dient dazu Mirroroperationen (Container Images aus einem Registry in ein anderes übertragen) zu unterstützen. 
Aufgrund dieser Plugin/Executable gleichheit können alle `oc-mirror` Aufrufe auch über `oc mirror` mit gleichen Argumenten erfolgen.

Das Plugin kann als `oc-mirror.tar.gz` aus dem gleichen Ordner wie das `oc` und `oc-install` Tool heruntergeladen werden.

Nach dem Download muss die einzelne `elf` Binary aus dem Archiv entpackt und auf der Bastionnode in einen Ordner im Pfad (e.g. nach `/usr/local/bin`) kopiert oder gelinkt werden. Dies reicht aus, damit `oc` das Plugin finden und laden kann. 
Testweise können mit `oc plugin list` alle installierten und verfügbaren Plugins angezeigt werden.

### Butane

## Ansible

### Ansible CLI

### Playbooks 

https://github.com/vagfed/ocp-ppc-install/tree/main/

## MiniQuay / MirrorRegistry

In einem disconnected Network wird eine Quelle ("Registry") zum bereitstellen der OCI Images benötigt. Existiert noch keine, kann eine RedHat MiniQuay schnell auf einer LPAR installiert werden um zumindest temporär als Registry zu dienen. Alternativ kann auch ein docker kompatibles Registry (wie das docker eigene) manuell installiert werden.

### MiniQuay Installer

Da die MiniQuay für disconnected Installationen gemacht ist, finden sich alle notwendigen DAteien für die Installation dieser in einer einzigen Binary verpackt in einer `.tar` Datei wieder. Diese kann 

hier heruntergeladen werden:  [https://console.redhat.com/openshift/downloads](https://console.redhat.com/openshift/downloads). 

Das `mirror-registry` Tool befindet sich unter "OpenShift disconnected installation tools". Wichtig: Hier muss noch die richtige Architektur (`ppc64le`) ausgewählt werden, da wir das Registry in dieser Anleitung ebenfalls auf der Bastion Node laufen lassen.

### Docker Registry

#### Import und Export von Images mit podman

