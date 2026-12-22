#!/usr/bin/env bash
set -euo pipefail

echo "==> Correction Étape 13 : contactEmail / contactTelephone dans AdminDashboard"

DASH="frontend/src/app/features/admin/dashboard/dashboard.component.ts"

sed -i 's/p\.auteurEmail/p.contactEmail/g' "$DASH"
sed -i 's/p\.auteurTelephone/p.contactTelephone/g' "$DASH"

# Mettre à jour aussi le script source pour éviter la régression
sed -i 's/p\.auteurEmail/p.contactEmail/g' frontend_step13_admin.sh
sed -i 's/p\.auteurTelephone/p.contactTelephone/g' frontend_step13_admin.sh

echo "==> Build Angular de vérification..."
(cd frontend && npm run build)

echo "==> Étape 13 corrigée avec succès."
