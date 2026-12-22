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
