#!/bin/bash
# Roda o 05_usuarios_banco.sh do grupo num processo separado.
#
# Por quê: o arquivo do grupo não é executável, então o entrypoint do MySQL o
# carrega com "." dentro do próprio shell. O "set -euo pipefail" dele vaza para
# o entrypoint, que quebra no arquivo seguinte ("$1: unbound variable"). No
# banco do grupo isso não aparece porque o 05 é o último arquivo.
bash /presente-init/05_usuarios_banco.sh
