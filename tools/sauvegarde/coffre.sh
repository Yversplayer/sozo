#!/usr/bin/env bash
# Le coffre des copies de nuit : un compartiment PRIVÉ Cloudflare R2, hors de
# Supabase et de Render. Mise en place et dépannage : docs/SAUVEGARDE.md.
#
#   bash tools/sauvegarde/coffre.sh deposer   copie.sauv                       dépose la copie du jour, puis fait le ménage
#   bash tools/sauvegarde/coffre.sh reprendre quotidien/AAAA-MM-JJ.sauv copie.sauv   rapporte une copie
#
# La copie arrive ici DÉJÀ chiffrée (backend/sauvegarde.py) : ce script ne voit
# ni la clé, ni l'adresse de la base. rclone est réglé par variables
# d'environnement : aucun secret écrit sur le disque. Le dépôt est PUBLIC, ses
# journaux aussi : on n'y affiche que la date de la copie.
set -euo pipefail

manque=()
for v in R2_ACCOUNT_ID R2_ACCESS_KEY_ID R2_SECRET_ACCESS_KEY R2_BUCKET; do
  if [ -z "${!v:-}" ]; then manque+=("$v"); fi
done
if [ "${#manque[@]}" -gt 0 ]; then
  echo "::error::Secrets absents : ${manque[*]} (Settings → Secrets and variables → Actions ; voir docs/SAUVEGARDE.md)."
  exit 1
fi

export RCLONE_CONFIG_R2_TYPE=s3
export RCLONE_CONFIG_R2_PROVIDER=Cloudflare
# R2_ENDPOINT, facultatif : un compartiment de juridiction européenne a une autre adresse.
export RCLONE_CONFIG_R2_ENDPOINT="${R2_ENDPOINT:-https://${R2_ACCOUNT_ID}.r2.cloudflarestorage.com}"
export RCLONE_CONFIG_R2_REGION=auto
export RCLONE_CONFIG_R2_ACCESS_KEY_ID="$R2_ACCESS_KEY_ID"
export RCLONE_CONFIG_R2_SECRET_ACCESS_KEY="$R2_SECRET_ACCESS_KEY"
# Le jeton n'a que les droits d'objets sur ce compartiment : rclone ne doit pas tenter de le créer.
export RCLONE_CONFIG_R2_NO_CHECK_BUCKET=true
coffre="r2:$R2_BUCKET"

case "${1:-}" in
  deposer)
    fichier="${2:?fichier à déposer}"
    jour="$(TZ=Africa/Kinshasa date +%F)"
    nom="quotidien/$jour.sauv"
    rclone copyto --quiet "$fichier" "$coffre/$nom"
    # La première copie réussie du mois devient la copie du mois : déjà là, on n'y touche plus.
    rclone copyto --quiet --ignore-existing "$fichier" "$coffre/mensuel/${jour:0:7}.sauv"
    echo "nom=$nom" >> "${GITHUB_OUTPUT:-/dev/null}"
    echo "Copie du $jour rangée dans le coffre."
    # Conservation : 31 nuits, puis une copie par mois pendant un an. Un ménage
    # raté se signale sans annuler la copie, qui est déjà à l'abri.
    if ! { rclone delete --quiet --min-age 32d "$coffre/quotidien" && rclone delete --quiet --min-age 370d "$coffre/mensuel"; }; then
      echo "::warning::Le ménage des anciennes copies a échoué ; la copie de cette nuit est bien rangée."
    fi
    ;;
  reprendre)
    rclone copyto --quiet "$coffre/${2:?nom de la copie dans le coffre}" "${3:?fichier où la ranger}"
    echo "Copie reprise dans le coffre."
    ;;
  *)
    echo "Usage : coffre.sh deposer <fichier> | reprendre <nom dans le coffre> <fichier>" >&2
    exit 2
    ;;
esac
