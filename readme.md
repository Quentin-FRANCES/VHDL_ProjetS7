# Simulation d’un processeur 8085 en VHDL

Projet de semestre 7 en EII à l’INSA. Le but est de simuler une version simplifiée du processeur 8085 et de suivre, dans les chronogrammes, ce qui se passe quand il exécute un programme.

## Comment ça marche

Le processeur lit les instructions dans une ROM de 128 octets. Pour chaque instruction, il passe par trois étapes : lecture en mémoire (*Fetch*), décodage (*Decode*) et exécution (*Execute*). Les données circulent sur 8 bits et les adresses sont codées sur 16 bits. Le banc de test relie le processeur à la ROM, à trois blocs de RAM et à une horloge.

![Schéma du 8085 simplifié avec ses registres, son unité de calcul et ses bus](images/architecture-8085.png)

*Architecture interne simplifiée du 8085, figure 1 du [sujet du projet](Projet_simulation_CPU_2026.pdf#page=2).*

## Les programmes de test

Les trois programmes sont définis dans [CPU_archi.vhd](CPU_archi.vhd). Pour choisir celui à exécuter, il suffit de changer la valeur initiale de `memoire` dans la ROM, dans [Devices_base.vhd](Devices_base.vhd).

- `Program_test1` teste les transferts entre registres et RAM ainsi que le saut inconditionnel `JMP`. On peut notamment suivre la valeur `AA` jusqu’à son écriture dans la troisième RAM.
- `Program_test2` teste les additions, les soustractions, les incréments, les décréments et les opérations logiques (`AND`, `OR`, `XOR`). Les résultats sont écrits dans la première RAM.
- `Program_test3` est chargé par défaut. Il teste les deux cas de `JZ` : le processeur saute à l’adresse `0x0040` après une soustraction qui donne zéro, puis continue à l’instruction suivante après une soustraction qui donne un résultat non nul.

## Lancer la simulation

Dans ModelSim ou Questa, compiler `CPU_archi.vhd`, `Devices_base.vhd` puis `Full_archi_base.vhd`, et lancer l’entité `test_archi_base` définie dans [Full_archi_base.vhd](Full_archi_base.vhd).

Dans la fenêtre de chronogrammes, suivre `CP` (compteur programme), `RI` (registre d’instruction) et `CPU_state` pour voir où en est le processeur. Pour le test de `JZ`, observer aussi `Z`, l’indicateur de résultat nul.
