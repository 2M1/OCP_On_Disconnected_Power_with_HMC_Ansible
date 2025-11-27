# Installation eines OpenShift Clusters auf Power mittels Ansible

## Umgebung

- bastion node (registry node)

## Vorhaben

- restricted network Installation

Da dies die häufigste Installationsvariante bei Kunden ist, wird hier auch eine Installation eines OCP Clusters ohne directen Netzwerkzugriff durchgeführt.

Am Ende soll ein OpenShift Cluster mit 3 Control-Planes (auch: Master Nodes) und 3 Workern stehen, welches abgeschottet laufen und Anwendung ausführen kann.

## Format der Doku

Diese Dokumentation ist in Markdown geschrieben und setzt sich aus mehreren Markdown files im Ordner steps zusammen (pro Schritt eines). Jeder Schritt erhält eine Datei mit einer Nummer (`XX_<<NAME>>.md`). Somit können neue Schritte schnell hinzugefügt werden. 
Jede Schrittdatei sollte nur Überschriften < h2 enthalten, wobei der Schritttitel am Beginn als h2 stehen sollte. 

Zum bauen einfach das beigefügte Makefile ausführen, um mithilfe von pandoc die pdf/html Datei zu erzeugen:

```bash
make html
# pdf:
make pdf
# while writing:
make watch
```

Anschließend sollte sich eine `OpenShift_with_Ansible_in_Disconnected_Environments.{html,pdf}` Datei im aktuellen Verzeichnis befinden.

## Formuliereungen

Diese Doku spiegelt den Ablauf unserer Installation wieder und ist sicher nicht der einzige Weg wie das Cluster am Ende aussehen kann. Formulierungen wie "normalerweis" deuten darauf hin, dass es gute Gründe geben kann, von der Doku abzuweichen.

