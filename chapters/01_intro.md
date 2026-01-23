# Ziel der Installation

Mit dieser Anleitunge/Dokumentation soll der Vorgang und mögliche Probleme sowie deren Lösungen einer OpenShift Cluster installation auf IBM Power in einem völlig disconnected environment dokumentiert werden. Weiterhin wird an das Cluster noch ein IBM Storage Scale cluster angefügt.

Die Installierte Umgebung wird über eine Hardware Management Console (HMC) gemanaged. Adaptionen für Power Virtualization Center (PowerVC) sind allerdings recht simpel machbar.
Da die LPARS selber erstellt werden entspricht dies einer automatisierten UserProvisionedInfrastructure (UPI) installation.

Weiterhin wird ein Großteil der Installation automatisiert durch ein Ansible script/Playbook durchgeführt. Das script muss jedoch für die Installation in einem disconnected Environment abgewandelt werden. 
Diese Anleitung ist daher sehr eng an dieses Playbook gekoppelt. 

Aus keinem tieferen Grund außer vorhandener Erfahrungen und durchgeführter Testinstallationen wird folgendes Ansible playbook verwendet: [https://github.com/vagfed/ocp-ppc-install](https://github.com/vagfed/ocp-ppc-install).

Weitere Playbooks mit den selben Zielen können jedoch genauso gut zum Erfolg führen.


## Openshift Version auswählen

- Openshift LTS Versionen haben immer eine gerade mittlere Versionsnummer (e.g 4.16.xx oder 4.20.xx).[^lts-versions]
[Liste der zertifizierten OpenShift Versionen nach Power Hardware.](https://catalog.redhat.com/en/search?searchType=Hardware&certified_architectures=ppc64le)

[^lts-versions]: [https://access.redhat.com/support/policy/updates/openshift](https://access.redhat.com/support/policy/updates/openshift)

\clearpage
