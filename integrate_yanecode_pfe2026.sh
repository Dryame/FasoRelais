#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
echo "==> 1. Génération des 16 images d'arrière-plan pour les sujets YaneCode 2026"

ASSETS_DIR="frontend/src/assets/projets"
mkdir -p "$ASSETS_DIR"

make_svg() {
  local file="$1" c1="$2" c2="$3" accent="$4" icon="$5"
  cat << SVG > "$ASSETS_DIR/$file"
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 800 500" preserveAspectRatio="xMidYMid slice">
  <defs>
    <linearGradient id="bg" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="$c1"/>
      <stop offset="100%" stop-color="$c2"/>
    </linearGradient>
    <pattern id="grid" width="40" height="40" patternUnits="userSpaceOnUse">
      <path d="M 40 0 L 0 0 0 40" fill="none" stroke="rgba(255,255,255,0.08)" stroke-width="1"/>
    </pattern>
  </defs>
  <rect width="800" height="500" fill="url(#bg)"/>
  <rect width="800" height="500" fill="url(#grid)"/>
  <circle cx="660" cy="120" r="150" fill="$accent" opacity="0.18"/>
  <circle cx="130" cy="410" r="170" fill="$accent" opacity="0.12"/>
  <g transform="translate(520,145) scale(2.2)" fill="none" stroke="rgba(255,255,255,0.88)" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
    $icon
  </g>
</svg>
SVG
}

ICON_AI='<path d="M12 2a4 4 0 0 0-4 4v1a4 4 0 0 0-3 6.9V17a4 4 0 0 0 4 4h6a4 4 0 0 0 4-4v-3.1A4 4 0 0 0 16 7V6a4 4 0 0 0-4-4z"/><circle cx="9" cy="13" r="1"/><circle cx="15" cy="13" r="1"/>'
ICON_CHAIN='<path d="M10 13a5 5 0 0 0 7.5.5l3-3a5 5 0 0 0-7-7l-1.5 1.5"/><path d="M14 11a5 5 0 0 0-7.5-.5l-3 3a5 5 0 0 0 7 7l1.5-1.5"/>'
ICON_SHIELD='<path d="M12 2l8 4v6c0 5-3.5 9-8 10-4.5-1-8-5-8-10V6l8-4z"/><path d="M9 12l2 2 4-4"/>'
ICON_IOT='<rect x="7" y="7" width="10" height="10" rx="2"/><path d="M9 3v4M15 3v4M9 17v4M15 17v4M3 9h4M3 15h4M17 9h4M17 15h4"/>'
ICON_DRONE='<circle cx="5" cy="5" r="2"/><circle cx="19" cy="5" r="2"/><circle cx="5" cy="19" r="2"/><circle cx="19" cy="19" r="2"/><rect x="9" y="9" width="6" height="6" rx="1"/><line x1="6.5" y1="6.5" x2="9" y2="9"/><line x1="17.5" y1="6.5" x2="15" y2="9"/><line x1="6.5" y1="17.5" x2="9" y2="15"/><line x1="17.5" y1="17.5" x2="15" y2="15"/>'
ICON_WEB='<circle cx="12" cy="12" r="9"/><line x1="3" y1="12" x2="21" y2="12"/><path d="M12 3a14 14 0 0 1 0 18 14 14 0 0 1 0-18z"/>'
ICON_CODE='<polyline points="8 6 3 12 8 18"/><polyline points="16 6 21 12 16 18"/><line x1="13" y1="4" x2="11" y2="20"/>'
ICON_CHART='<line x1="4" y1="20" x2="20" y2="20"/><rect x="6" y="11" width="3" height="9"/><rect x="11" y="7" width="3" height="13"/><rect x="16" y="13" width="3" height="7"/>'

# Data Science & IA (01-04)
make_svg "yc-01.svg" "#1e1b4b" "#0e7490" "#38bdf8" "$ICON_CHART"
make_svg "yc-02.svg" "#312e81" "#0369a1" "#818cf8" "$ICON_AI"
make_svg "yc-03.svg" "#1e293b" "#4f46e5" "#a5b4fc" "$ICON_AI"
make_svg "yc-04.svg" "#064e3b" "#0f766e" "#34d399" "$ICON_CHART"

# Cybersécurité & Blockchain (05-08)
make_svg "yc-05.svg" "#450a0a" "#7f1d1d" "#fca5a5" "$ICON_SHIELD"
make_svg "yc-06.svg" "#0f172a" "#1e3a8a" "#60a5fa" "$ICON_SHIELD"
make_svg "yc-07.svg" "#3b0764" "#581c87" "#d8b4fe" "$ICON_CHAIN"
make_svg "yc-08.svg" "#0c4a6e" "#1d4ed8" "#93c5fd" "$ICON_CHAIN"

# IoT & Systèmes Embarqués (09-12)
make_svg "yc-09.svg" "#14532d" "#166534" "#86efac" "$ICON_DRONE"
make_svg "yc-10.svg" "#78350f" "#b45309" "#fde68a" "$ICON_IOT"
make_svg "yc-11.svg" "#0f3d3e" "#0d9488" "#5eead4" "$ICON_IOT"
make_svg "yc-12.svg" "#1e3a8a" "#0284c7" "#7dd3fc" "$ICON_IOT"

# Développement Web & Mobile (13-16)
make_svg "yc-13.svg" "#0f172a" "#1d4ed8" "#60a5fa" "$ICON_WEB"
make_svg "yc-14.svg" "#4c1d95" "#6d28d9" "#c4b5fd" "$ICON_CHART"
make_svg "yc-15.svg" "#065f46" "#047857" "#6ee7b7" "$ICON_WEB"
make_svg "yc-16.svg" "#9a3412" "#c2410c" "#fdba74" "$ICON_CODE"

echo "==> 2. Migration Flyway V5 : intégration PFE 2026 YaneCode + nettoyage EPO"

MIG="backend/src/main/resources/db/migration/V5__yanecode_pfe2026_and_clean_epo.sql"
cat << 'SQL' > "$MIG"
-- ============================================================
-- FasoRelais - Migration V5
-- 1) Remplace les références EPO par Yameogo Idrissa / YaneCode Digital
-- 2) Insère les 16 sujets PFE 2026 (YaneCode Digital) dans le catalogue
-- ============================================================

UPDATE projet
SET auteur_nom = $$Yameogo Idrissa$$,
    auteur_email = $$yamidrissa@epo.gov.bf$$,
    auteur_telephone = $$05818959$$,
    encadrant = $$YaneCode Digital$$,
    consentement_contact = TRUE
WHERE auteur_nom ILIKE $$%EPO%$$
   OR encadrant ILIKE $$%KAFANDO%$$;

-- Data Science & Intelligence Artificielle
INSERT INTO projet (titre, type, resume, annee, domaine, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Cartographie intelligente du stress hydrique et du potentiel d'adaptation agricole$$, $$PFE$$, $$Cartographie intelligente du stress hydrique et du potentiel d'adaptation agricole. | Domaine : Data Science & Intelligence Artificielle | Source : YaneCode Digital (PFE 2026).$$, 2026, $$Data Science & IA$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/yc-01.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Cartographie intelligente du stress hydrique et du potentiel d'adaptation agricole$$);

INSERT INTO projet (titre, type, resume, annee, domaine, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Système de recommandation d'orientation académique basé sur un chatbot d'analyse de personnalité$$, $$PFE$$, $$Système de recommandation d'orientation académique basé sur un chatbot d'analyse de personnalité. | Domaine : Data Science & Intelligence Artificielle | Source : YaneCode Digital (PFE 2026).$$, 2026, $$Data Science & IA$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$STANDARD$$, $$/assets/projets/yc-02.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Système de recommandation d'orientation académique basé sur un chatbot d'analyse de personnalité$$);

INSERT INTO projet (titre, type, resume, annee, domaine, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Modèle multimodal d'aide au diagnostic médical à partir de radiographies$$, $$PFE$$, $$Modèle multimodal d'aide au diagnostic médical à partir de radiographies. | Domaine : Data Science & Intelligence Artificielle | Source : YaneCode Digital (PFE 2026).$$, 2026, $$Data Science & IA$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$AVANCE$$, $$/assets/projets/yc-03.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Modèle multimodal d'aide au diagnostic médical à partir de radiographies$$);

INSERT INTO projet (titre, type, resume, annee, domaine, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Prédiction des pannes machines dans la chaîne de production laitière à l'aide de l'IA$$, $$PFE$$, $$Prédiction des pannes machines dans la chaîne de production laitière à l'aide de l'IA. | Domaine : Data Science & Intelligence Artificielle | Source : YaneCode Digital (PFE 2026).$$, 2026, $$Data Science & IA$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/yc-04.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Prédiction des pannes machines dans la chaîne de production laitière à l'aide de l'IA$$);

-- Cybersécurité & Blockchain
INSERT INTO projet (titre, type, resume, annee, domaine, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Système intelligent de détection d'attaques dans les environnements médicaux connectés$$, $$PFE$$, $$Système intelligent de détection d'attaques dans les environnements médicaux connectés. | Domaine : Cybersécurité & Blockchain | Source : YaneCode Digital (PFE 2026).$$, 2026, $$Cybersécurité & Blockchain$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$AVANCE$$, $$/assets/projets/yc-05.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Système intelligent de détection d'attaques dans les environnements médicaux connectés$$);

INSERT INTO projet (titre, type, resume, annee, domaine, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Sécurité des villes intelligentes : une approche innovante basée sur l'analyse comportementale$$, $$PFE$$, $$Sécurité des villes intelligentes : une approche innovante basée sur l'analyse comportementale. | Domaine : Cybersécurité & Blockchain | Source : YaneCode Digital (PFE 2026).$$, 2026, $$Cybersécurité & Blockchain$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$AVANCE$$, $$/assets/projets/yc-06.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Sécurité des villes intelligentes : une approche innovante basée sur l'analyse comportementale$$);

INSERT INTO projet (titre, type, resume, annee, domaine, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Développement d'un module d'authentification sécurisé à base de tokens blockchain$$, $$PFE$$, $$Développement d'un module d'authentification sécurisé à base de tokens blockchain. | Domaine : Cybersécurité & Blockchain | Source : YaneCode Digital (PFE 2026).$$, 2026, $$Cybersécurité & Blockchain$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/yc-07.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Développement d'un module d'authentification sécurisé à base de tokens blockchain$$);

INSERT INTO projet (titre, type, resume, annee, domaine, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Automatisation de la génération et de la vérification des diplômes via smart contracts$$, $$PFE$$, $$Automatisation de la génération et de la vérification des diplômes via smart contracts. | Domaine : Cybersécurité & Blockchain | Source : YaneCode Digital (PFE 2026).$$, 2026, $$Cybersécurité & Blockchain$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/yc-08.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Automatisation de la génération et de la vérification des diplômes via smart contracts$$);

-- IoT & Systèmes Embarqués
INSERT INTO projet (titre, type, resume, annee, domaine, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Drone agricole intelligent pour la détection de l'état des cultures et l'analyse des sols$$, $$PFE$$, $$Drone agricole intelligent pour la détection de l'état des cultures et l'analyse des sols. | Domaine : IoT & Systèmes Embarqués | Source : YaneCode Digital (PFE 2026).$$, 2026, $$IoT & Embarqué$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$AVANCE$$, $$/assets/projets/yc-09.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Drone agricole intelligent pour la détection de l'état des cultures et l'analyse des sols$$);

INSERT INTO projet (titre, type, resume, annee, domaine, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Cartable connecté pour l'initiation à la robotique et à la programmation chez les enfants$$, $$PFE$$, $$Cartable connecté pour l'initiation à la robotique et à la programmation chez les enfants. | Domaine : IoT & Systèmes Embarqués | Source : YaneCode Digital (PFE 2026).$$, 2026, $$IoT & Embarqué$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$STANDARD$$, $$/assets/projets/yc-10.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Cartable connecté pour l'initiation à la robotique et à la programmation chez les enfants$$);

INSERT INTO projet (titre, type, resume, annee, domaine, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Système IoT intelligent de détection et d'alerte des arrêts de machines industrielles$$, $$PFE$$, $$Système IoT intelligent de détection et d'alerte des arrêts de machines industrielles. | Domaine : IoT & Systèmes Embarqués | Source : YaneCode Digital (PFE 2026).$$, 2026, $$IoT & Embarqué$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/yc-11.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Système IoT intelligent de détection et d'alerte des arrêts de machines industrielles$$);

INSERT INTO projet (titre, type, resume, annee, domaine, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Station embarquée d'analyse environnementale avec capteurs multisources$$, $$PFE$$, $$Station embarquée d'analyse environnementale avec capteurs multisources. | Domaine : IoT & Systèmes Embarqués | Source : YaneCode Digital (PFE 2026).$$, 2026, $$IoT & Embarqué$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/yc-12.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Station embarquée d'analyse environnementale avec capteurs multisources$$);

-- Développement Web & Mobile
INSERT INTO projet (titre, type, resume, annee, domaine, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Application web de gestion et de suivi de flotte logistique en temps réel$$, $$PFE$$, $$Application web de gestion et de suivi de flotte logistique en temps réel. | Domaine : Développement Web & Mobile | Source : YaneCode Digital (PFE 2026).$$, 2026, $$Développement Web & Mobile$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$STANDARD$$, $$/assets/projets/yc-13.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Application web de gestion et de suivi de flotte logistique en temps réel$$);

INSERT INTO projet (titre, type, resume, annee, domaine, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Plateforme de suivi des performances des joueurs durant les compétitions (CAN 2025 / Coupe du Monde 2026)$$, $$PFE$$, $$Plateforme de suivi des performances des joueurs durant les compétitions (CAN 2025 / Coupe du Monde 2026). | Domaine : Développement Web & Mobile | Source : YaneCode Digital (PFE 2026).$$, 2026, $$Développement Web & Mobile$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$STANDARD$$, $$/assets/projets/yc-14.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Plateforme de suivi des performances des joueurs durant les compétitions (CAN 2025 / Coupe du Monde 2026)$$);

INSERT INTO projet (titre, type, resume, annee, domaine, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Plateforme interactive d'analyse de l'impact climatique sur les rendements agricoles mondiaux$$, $$PFE$$, $$Plateforme interactive d'analyse de l'impact climatique sur les rendements agricoles mondiaux. | Domaine : Développement Web & Mobile | Source : YaneCode Digital (PFE 2026).$$, 2026, $$Développement Web & Mobile$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/yc-15.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Plateforme interactive d'analyse de l'impact climatique sur les rendements agricoles mondiaux$$);

INSERT INTO projet (titre, type, resume, annee, domaine, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Application éducative personnalisée basée sur des histoires interactives pour enfants$$, $$PFE$$, $$Application éducative personnalisée basée sur des histoires interactives pour enfants. | Domaine : Développement Web & Mobile | Source : YaneCode Digital (PFE 2026).$$, 2026, $$Développement Web & Mobile$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$STANDARD$$, $$/assets/projets/yc-16.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Application éducative personnalisée basée sur des histoires interactives pour enfants$$);
SQL

echo "==> 3. Application de la migration V5 via Flyway"
(cd backend && mvn -q -DskipTests package)
java -jar backend/target/api-0.0.1-SNAPSHOT.jar --spring.main.web-application-type=none >/dev/null

echo "==> 4. Suppression des mentions EPO dans les templates Angular"
FE="frontend/src/app"

# Remplacer les textes EPO dans les templates par YaneCode / Yameogo Idrissa
sed -i 's/EPO & Terrain/YaneCode \& Terrain/g' "$FE/features/accueil/accueil.component.ts"
sed -i 's/Projets tutorés EPO/Sujets PFE 2026/g' "$FE/app.component.ts"
sed -i 's/16 sujets tutorés EPO/Sujets PFE 2026/g' "$FE/features/besoins/besoins.component.ts"
sed -i 's/(EPO, Ansible, DNS...)/(IA, Blockchain, IoT, Web...)/g' "$FE/features/catalogue/catalogue.component.ts"

# Sécurité Angular : échapper les @ dans les templates app.component.ts
sed -i 's/yamidrissa@epo\.gov\.bf/yamidrissa\&#64;epo.gov.bf/g' "$FE/app.component.ts" || true
sed -i 's/contact@fasorelais\.bf/contact\&#64;fasorelais.bf/g' "$FE/app.component.ts" || true

echo "==> 5. Vérification en base (projets sans EPO + nouveaux YaneCode 2026)"
PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db -P pager=off \
  -c "SELECT auteur_nom, encadrant, COUNT(*) AS total FROM projet GROUP BY auteur_nom, encadrant ORDER BY total DESC;"

PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db -P pager=off \
  -c "SELECT domaine, niveau_complexite, COUNT(*) FROM projet WHERE encadrant = 'YaneCode Digital' GROUP BY domaine, niveau_complexite ORDER BY domaine, niveau_complexite;"

echo "==> 6. Build Angular de vérification"
(cd frontend && npm run build)

echo ""
echo "=================================================================="
echo "TERMINÉ : 16 sujets PFE 2026 YaneCode intégrés (auteur Yameogo Idrissa)"
echo "Mentions EPO supprimées du catalogue, de l'accueil et des besoins."
echo "=================================================================="
