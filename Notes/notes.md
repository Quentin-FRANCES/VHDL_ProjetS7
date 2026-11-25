# Notes

## Répartition du travail

1. Charge, sauvegarde, initialisation, jmp, nop -> Nicolas
2. Gestion Mémoire (mov vers mem) -> Quentin
3. Incrementation, decrementation, Addition, Soustraction -> Nicolas
5. Opérations logiques (AND, OR, XOR) -> Quentin

## Idées "d'architecture"
Un gros case dispatche ver sune procédure par instruction, chacune conentant sa propre logique et ses deux "wait on clk until clk='1'" pour avoir la latence minimale à chaque fois.
On rajoute une procedure readOperand (lire 1 octet +  incrementer CP) et readAdress (lire 2 octets (LSB puis MSB -> Addr 16bits) - Lecture des opérandes qui suivent l'opcode dans le flux d'instruction, nécessaire dès qu'une instruction est annotée "nécessite 1/2 octet(s) à suivre". Je crois. Reviens à faire un fetch, mais avec un nom plus clair pour pas confondre
<!> Mettre tous les signaux dans les procedures pour pouvoir à chaque fois gérer les 'Z'
Le readOperand/readAdress est typiquement utile sur MOVM_X_X -> L'adresse vient après l'opcode, donc il faut la récuperer pendant l'execution de l'instruction.