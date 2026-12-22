#!/usr/bin/env bash
set -euo pipefail

MIGRATION_DIR="backend/src/main/resources/db/migration"
mkdir -p "$MIGRATION_DIR"
rm -f "$MIGRATION_DIR/.gitkeep"

echo "==> Étape 2 : Création de la migration Flyway V1__init.sql"

cat << 'SQL' > "$MIGRATION_DIR/V1__init.sql"
-- ============================================================
-- FasoRelais - Migration Flyway V1 : schéma initial (MVP V1)
-- ============================================================

CREATE TABLE admin_utilisateur (
    id BIGSERIAL PRIMARY KEY,
    nom VARCHAR(120) NOT NULL,
    email VARCHAR(180) NOT NULL UNIQUE,
    mot_de_passe_hache VARCHAR(255) NOT NULL,
    role VARCHAR(30) NOT NULL DEFAULT 'ADMIN',
    date_creation TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE structure (
    id BIGSERIAL PRIMARY KEY,
    nom VARCHAR(180) NOT NULL,
    type VARCHAR(60) NOT NULL,
    ville VARCHAR(100),
    contact VARCHAR(180),
    consentement_affichage_coordonnees BOOLEAN NOT NULL DEFAULT FALSE,
    date_creation TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE besoin (
    id BIGSERIAL PRIMARY KEY,
    titre VARCHAR(200) NOT NULL,
    probleme TEXT NOT NULL,
    lieu VARCHAR(150),
    contraintes TEXT,
    statut VARCHAR(40) NOT NULL DEFAULT 'EN_ATTENTE',
    code_suivi VARCHAR(60) UNIQUE,
    structure_id BIGINT REFERENCES structure(id),
    date_creation TIMESTAMP NOT NULL DEFAULT NOW(),
    date_verification TIMESTAMP
);

CREATE TABLE projet (
    id BIGSERIAL PRIMARY KEY,
    titre VARCHAR(200) NOT NULL,
    type VARCHAR(30) NOT NULL,
    resume TEXT,
    annee INT,
    domaine VARCHAR(120),
    ville VARCHAR(100),
    chemin_pdf VARCHAR(500),
    taille_pdf BIGINT,
    statut VARCHAR(40) NOT NULL DEFAULT 'EN_ATTENTE',
    auteur_nom VARCHAR(180) NOT NULL,
    auteur_email VARCHAR(180),
    auteur_telephone VARCHAR(40),
    encadrant VARCHAR(180),
    consentement_contact BOOLEAN NOT NULL DEFAULT FALSE,
    date_creation TIMESTAMP NOT NULL DEFAULT NOW(),
    date_publication TIMESTAMP
);

CREATE TABLE journal_validation (
    id BIGSERIAL PRIMARY KEY,
    type_element VARCHAR(30) NOT NULL,
    id_element BIGINT NOT NULL,
    action VARCHAR(30) NOT NULL,
    motif TEXT,
    admin_id BIGINT REFERENCES admin_utilisateur(id),
    date_action TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_projet_statut ON projet(statut);
CREATE INDEX idx_besoin_statut ON besoin(statut);
CREATE INDEX idx_projet_type ON projet(type);
CREATE INDEX idx_projet_annee ON projet(annee);
CREATE INDEX idx_projet_domaine ON projet(domaine);
CREATE INDEX idx_projet_ville ON projet(ville);
SQL

echo "Fichier créé : $MIGRATION_DIR/V1__init.sql"
echo "==> Validation syntaxique à blanc (BEGIN / ROLLBACK)..."

{
  echo "BEGIN;"
  cat "$MIGRATION_DIR/V1__init.sql"
  echo "ROLLBACK;"
} | PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db -v ON_ERROR_STOP=1

echo "==> Vérification que la base est restée vide :"
PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db -c "\dt"

echo "==> Étape 2 terminée."
