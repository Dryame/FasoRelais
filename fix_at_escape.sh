#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

echo "==> Remplacement de yamidrissa@epo.gov.bf par yamidrissa&#64;epo.gov.bf dans les templates Angular..."

# Remplacer dans tous les fichiers .ts du frontend
find frontend/src/app -name "*.ts" -type f -exec sed -i 's/yamidrissa@epo\.gov\.bf/yamidrissa\&#64;epo.gov.bf/g' {} +

# Sécurité : remplacer aussi contact@fasorelais.bf s'il reste des occurrences non échappées
find frontend/src/app -name "*.ts" -type f -exec sed -i 's/contact@fasorelais\.bf/contact\&#64;fasorelais.bf/g' {} +

# Mettre à jour aussi le script source
sed -i 's/yamidrissa@epo\.gov\.bf/yamidrissa\&#64;epo.gov.bf/g' final_cleanup_design.sh || true

echo "==> Vérification des occurrences restantes dans les templates :"
grep -rn "@epo\|@fasorelais" frontend/src/app --include="*.ts" || echo "Aucune occurrence brute restante (OK)."

echo "==> Build Angular de vérification..."
(cd frontend && npm run build)

echo "==> Correction terminée avec succès."
