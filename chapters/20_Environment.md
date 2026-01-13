
\clearpage
# Umgebung

In diesem Abschnitt wird die Umgebung der Installation, sowie die resultierende Clusterarchitektur beschrieben.

## Architektur

Das Cluster besteht wie üblich aus:
- einer bastion Node für Services und Installation
- einer temporären Bootstrap node
- mind. 3 Control-Plane-Node (Anzahl muss zwingend ungerade sein, um interne Votums über einen good-state entscheiden zu können)
- mind. 2 Worker Node
- 2 Storage Quorum Nodes (eine wird vorher als bootstrap node verwendet)

In diesem Anwendungsfall wurde das Cluster weiterhin für erhöhte Ausfallsicherheit über zwei Rechenzentren (RZs) verteilt. Dabei wurden die Knoten wie folgt aufgeteilt:

| RZ1                               | RZ2                    |
| --------------------------------- | ---------------------- |
| - bastion Node                    | - 1 Control Plane Node |
| - bootstrap Node/Storage quorum 1 | - 2 Worker Nodes       |
| - 2 Control Plane Nodes           | - Storage Quorum 2     |
| - 1 Worker Node                   |                        |

Wichtig ist hierbei, zu beachten, dass OpenShift Cluster standardmäßig nicht gut mit hohen Latenzen zwischen den Control-Nodes klarkommen. Bei hohe Latenz oder komplexeren Setups empfiehlt sich daher pro RZ ein eigenens Cluster auf denen die gleiche Applikation läuft um dann ein Loadbalancing zwischen den Clustern durchzuführen.
Dies hat auch den Vorteil, dass geografische Nähe besser gebalanced werden kann und Failover einfacher werden / auf Loadbalancer Ebene stattfinden. [^multicluster] [^clusterloadbalancing]

[^clusterloadbalancing]: [https://www.redhat.com/en/blog/global-load-balancer-for-openshift-clusters-an-operator-based-approach](https://www.redhat.com/en/blog/global-load-balancer-for-openshift-clusters-an-operator-based-approach)
[^multicluster]: [https://www.redhat.com/en/blog/deploying-openshift-applications-multiple-datacenters?extIdCarryOver=true&sc_cid=RHCTG0180000382536](https://www.redhat.com/en/blog/deploying-openshift-applications-multiple-datacenters?extIdCarryOver=true&sc_cid=RHCTG0180000382536)


```mermaid
C4Context
    title Open Shift Cluster Architecture

    System_Boundary(RZ1, "Rechenzentrum 1") {
        System(bastion, "Bastion Node")
    }

    System_Boundary(RZ2, "Rechenzentrum 2") {
        System(c3,  "Control-Plane Node 3")
    }
```

## LPARs



## Netzwerk

### Subnetz auswahl

### notwendige Ports

### DNS