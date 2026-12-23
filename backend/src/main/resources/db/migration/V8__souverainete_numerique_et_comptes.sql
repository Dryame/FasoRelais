ALTER TABLE besoin ADD COLUMN IF NOT EXISTS axe_souverainete VARCHAR(120);
UPDATE besoin SET axe_souverainete = 'Données & Gouvernance locale' WHERE axe_souverainete IS NULL;

INSERT INTO structure (nom, type, ville, contact, consentement_affichage_coordonnees)
SELECT 'ANPTIC — Agence Nationale de Promotion des TIC', 'Établissement public', 'Ouagadougou', 'contact@anptic.gov.bf', TRUE
WHERE NOT EXISTS (SELECT 1 FROM structure WHERE nom = 'ANPTIC — Agence Nationale de Promotion des TIC');

INSERT INTO structure (nom, type, ville, contact, consentement_affichage_coordonnees)
SELECT 'Coopérative Wend-Panga', 'Coopérative agricole', 'Koudougou', '+226 70 11 22 33', TRUE
WHERE NOT EXISTS (SELECT 1 FROM structure WHERE nom = 'Coopérative Wend-Panga');

INSERT INTO structure (nom, type, ville, contact, consentement_affichage_coordonnees)
SELECT 'CSPS de Bogodogo', 'Centre de santé', 'Ouagadougou', '+226 75 55 44 33', FALSE
WHERE NOT EXISTS (SELECT 1 FROM structure WHERE nom = 'CSPS de Bogodogo');

INSERT INTO structure (nom, type, ville, contact, consentement_affichage_coordonnees)
SELECT 'Mairie de Bobo-Dioulasso', 'Collectivité territoriale', 'Bobo-Dioulasso', 'direction@mairiebobo.bf', TRUE
WHERE NOT EXISTS (SELECT 1 FROM structure WHERE nom = 'Mairie de Bobo-Dioulasso');

INSERT INTO structure (nom, type, ville, contact, consentement_affichage_coordonnees)
SELECT 'Réseau des Radios Communautaires du Faso', 'Association', 'Ouagadougou', '+226 78 90 12 34', TRUE
WHERE NOT EXISTS (SELECT 1 FROM structure WHERE nom = 'Réseau des Radios Communautaires du Faso');

INSERT INTO besoin (titre, probleme, lieu, contraintes, statut, code_suivi, structure_id, date_creation, date_verification, axe_souverainete)
VALUES
('Plateforme souveraine de gestion des archives administratives locales','Les communes conservent encore leurs actes d’état civil sur papier vulnérable sans sauvegarde numérique locale.','Bobo-Dioulasso','Hébergement local obligatoire, faible bande passante, chiffrement, hors-ligne.','VERIFIE_OUVERT','BES-SOV-001',(SELECT id FROM structure WHERE nom = 'Mairie de Bobo-Dioulasso' LIMIT 1),NOW(),NOW(),'Données & Gouvernance locale'),
('Annuaire national hors-ligne des coopératives agricoles','Absence de base partagée accessible en zone rurale pour suivre membres, récoltes et prix planchers.','Koudougou','Hors-ligne, synchronisation différée, langues nationales, SMS/USSD.','VERIFIE_OUVERT','BES-SOV-002',(SELECT id FROM structure WHERE nom = 'Coopérative Wend-Panga' LIMIT 1),NOW(),NOW(),'Réseaux ruraux & Connectivité'),
('Dossier patient souverain et interopérable pour centres de santé','Perte du suivi des grossesses et vaccinations lors des transferts faute de dossier numérique local.','Ouagadougou','Serveur local autonome, accès strict, sauvegardes quotidiennes, conformité CIL.','VERIFIE_OUVERT','BES-SOV-003',(SELECT id FROM structure WHERE nom = 'CSPS de Bogodogo' LIMIT 1),NOW(),NOW(),'Santé numérique & Protection des données'),
('Portail de diffusion en langues nationales pour radios communautaires','Contenus agricoles et sanitaires locaux non archivés ni traduits en mooré, dioula et fulfuldé.','Ouagadougou','Audio léger, catalogue hors-ligne, souveraineté éditoriale.','VERIFIE_OUVERT','BES-SOV-004',(SELECT id FROM structure WHERE nom = 'Réseau des Radios Communautaires du Faso' LIMIT 1),NOW(),NOW(),'Inclusion & Langues nationales'),
('Infrastructure cloud souveraine et sauvegarde distribuée pour PME','Dépendance à des services cloud étrangers coûteux et coupures internationales.','Ouagadougou','Auto-hébergeable, réplication locale, chiffrement, coût FCFA maîtrisé.','VERIFIE_OUVERT','BES-SOV-005',(SELECT id FROM structure WHERE nom = 'ANPTIC — Agence Nationale de Promotion des TIC' LIMIT 1),NOW(),NOW(),'Cloud souverain & Hébergement'),
('Détection des attaques sur les services publics numériques locaux','Portails ministériels scannés sans supervision continue ni plan de réponse.','Ouagadougou','Supervision open-source, journaux centralisés, alertes en français.','VERIFIE_OUVERT','BES-SOV-006',(SELECT id FROM structure WHERE nom = 'ANPTIC — Agence Nationale de Promotion des TIC' LIMIT 1),NOW(),NOW(),'Cybersécurité & Infrastructures critiques'),
('Passerelle de paiement mobile locale résiliente pour commerces de quartier','Pertes de ventes lors des coupures réseau car transactions dépendantes d’une connectivité permanente.','Ouagadougou','Validation différée hors-ligne, USSD de secours, Orange/Moov Money, traçabilité locale.','VERIFIE_OUVERT','BES-SOV-007',(SELECT id FROM structure WHERE nom = 'Mairie de Bobo-Dioulasso' LIMIT 1),NOW(),NOW(),'Identité & Paiement local'),
('Cartographie participative des points d’eau et alertes sécheresse','Comités villageois sans outil simple pour signaler l’état des forages et anticiper le stress hydrique.','Koudougou','Mobile léger, GPS hors-ligne, tableau de bord communal.','VERIFIE_OUVERT','BES-SOV-008',(SELECT id FROM structure WHERE nom = 'Coopérative Wend-Panga' LIMIT 1),NOW(),NOW(),'Données & Gouvernance locale'),
('Gestion locale et traçable des stocks de céréales communautaires','Stocks gérés sur cahier, pertes sans visibilité entrées/sorties.','Koudougou','Interface simple, hors-ligne, imprimés locaux, faible coût matériel.','VERIFIE_OUVERT','BES-SOV-009',(SELECT id FROM structure WHERE nom = 'Coopérative Wend-Panga' LIMIT 1),NOW(),NOW(),'Données & Gouvernance locale'),
('Gestion des rendez-vous et alertes vaccinales au centre de santé','File d’attente manuelle et rendez-vous perdus sans rappel adapté.','Ouagadougou','SMS, hébergement local, protection des données de santé.','VERIFIE_OUVERT','BES-SOV-010',(SELECT id FROM structure WHERE nom = 'CSPS de Bogodogo' LIMIT 1),NOW(),NOW(),'Santé numérique & Protection des données'),
('Laboratoire d’initiation aux logiciels libres et à la cybersécurité locale','Jeunes des quartiers périphériques sans encadrement aux outils libres et bonnes pratiques sécurité.','Bobo-Dioulasso','Matériel modeste, contenus en français, guides reproductibles.','VERIFIE_OUVERT','BES-SOV-011',(SELECT id FROM structure WHERE nom = 'Mairie de Bobo-Dioulasso' LIMIT 1),NOW(),NOW(),'Inclusion & Langues nationales'),
('Système d’archivage et de vérification des diplômes nationaux','Vérification manuelle longue et risque de falsification dans les recrutements.','Ouagadougou','Empreinte cryptographique, registre local sécurisé, consultation contrôlée.','VERIFIE_OUVERT','BES-SOV-012',(SELECT id FROM structure WHERE nom = 'ANPTIC — Agence Nationale de Promotion des TIC' LIMIT 1),NOW(),NOW(),'Identité & Paiement local')
ON CONFLICT (code_suivi) DO NOTHING;
