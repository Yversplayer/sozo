#!/usr/bin/env bash
# Les outils de la copie de nuit, sur la machine de GitHub (Ubuntu 24.04) :
#   · rclone, depuis les paquets d'Ubuntu (rien de téléchargé puis exécuté à la main) ;
#   · les deux seules bibliothèques Python dont la sauvegarde a besoin, aux
#     versions exactes de requirements.txt : le reste du serveur n'a rien à
#     faire à côté de la clé et de l'adresse de la base.
set -euo pipefail
sudo apt-get -o Acquire::Retries=3 update -qq
sudo apt-get -o Acquire::Retries=3 install -y -qq rclone > /dev/null
paquets="$(mktemp)"
grep -E '^(psycopg|cryptography)' requirements.txt > "$paquets"
python -m pip install --quiet --disable-pip-version-check -r "$paquets"
rm -f "$paquets"
