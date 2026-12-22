#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

echo "==> Désactivation de l'inlining des polices dans angular.json..."

node - << 'NODE'
const fs = require('fs');
const file = 'frontend/angular.json';
const json = JSON.parse(fs.readFileSync(file, 'utf8'));

const projectName = Object.keys(json.projects)[0];
const buildConfig = json.projects[projectName].architect.build;

// S'assurer que configurations.production existe
buildConfig.configurations = buildConfig.configurations || {};
buildConfig.configurations.production = buildConfig.configurations.production || {};

// Fusionner les options d'optimisation existantes avec fonts.inline = false
const prod = buildConfig.configurations.production;
const currentOptimization = prod.optimization;

if (typeof currentOptimization === 'object' && currentOptimization !== null) {
  currentOptimization.fonts = { inline: false };
} else {
  prod.optimization = {
    scripts: true,
    styles: { minify: true, inlineCritical: false },
    fonts: { inline: false }
  };
}

fs.writeFileSync(file, JSON.stringify(json, null, 2));
console.log('angular.json mis à jour : fonts.inline = false');
NODE

echo "==> Vérification du build..."
(cd frontend && npm run build)

echo "==> Build terminé avec succès."
