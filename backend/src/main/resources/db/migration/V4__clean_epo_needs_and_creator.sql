-- ============================================================
-- FasoRelais - Migration V4
-- 1) Retire les 16 thèmes EPO de la table besoin (ils sont dans projet/catalogue)
-- 2) Associe les coordonnées du concepteur / contact aux projets EPO
-- ============================================================

DELETE FROM besoin WHERE code_suivi LIKE 'EPO-2026-%';

UPDATE projet
SET auteur_email = 'yamidrissa@epo.gov.bf',
    auteur_telephone = '05818959',
    consentement_contact = TRUE
WHERE auteur_nom = 'École Polytechnique de Ouagadougou (EPO)';
