-- ============================================================
-- FasoRelais - Migration V3
-- Ajout niveau_complexite + image_couverture sur projet
-- Insertion des 16 projets tutorés EPO dans le Catalogue (PUBLIE)
-- ============================================================

ALTER TABLE projet ADD COLUMN IF NOT EXISTS niveau_complexite VARCHAR(30) NOT NULL DEFAULT 'INTERMEDIAIRE';
ALTER TABLE projet ADD COLUMN IF NOT EXISTS image_couverture VARCHAR(500);

INSERT INTO projet (
    titre, type, resume, annee, domaine, ville,
    chemin_pdf, taille_pdf, statut,
    auteur_nom, auteur_email, auteur_telephone, encadrant,
    consentement_contact, date_creation, date_publication,
    niveau_complexite, image_couverture
)
SELECT
    $$Thème 1 : Annuaire centralisé et authentification unique dans un parc hétérogène Windows / Linux$$,
    $$PFE$$,
    $$Déployer un contrôleur de domaine, créer l'arborescence des unités d'organisation, des groupes et des comptes, puis définir des stratégies de groupe (mots de passe, verrouillage, mappage de lecteurs). Intégrer des postes Windows et Linux au domaine et mettre en place l'authentification unique Kerberos. | Outils : Windows Server (version d'évaluation) ou Samba AD / FreeIPA, VirtualBox ou Proxmox VE, SSSD. | Livrables : Maquette fonctionnelle, schéma de l'annuaire, stratégies de groupe documentées, procédure d'intégration des postes.$$,
    2026, $$Réseaux & Systèmes$$, $$Ouagadougou$$,
    NULL, NULL, $$PUBLIE$$,
    $$École Polytechnique de Ouagadougou (EPO)$$, NULL, NULL, $$Ing. KAFANDO Alassane$$,
    TRUE, NOW(), NOW(),
    $$AVANCE$$, $$/assets/projets/epo-01.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Thème 1 : Annuaire centralisé et authentification unique dans un parc hétérogène Windows / Linux$$);

INSERT INTO projet (
    titre, type, resume, annee, domaine, ville,
    chemin_pdf, taille_pdf, statut,
    auteur_nom, auteur_email, auteur_telephone, encadrant,
    consentement_contact, date_creation, date_publication,
    niveau_complexite, image_couverture
)
SELECT
    $$Thème 2 : Services réseau d'infrastructure en haute disponibilité : DNS, DHCP et NTP$$,
    $$PFA$$,
    $$Concevoir le plan d'adressage et la zone DNS d'une entreprise fictive, déployer deux serveurs DNS maître/esclave avec DNSSEC et un DHCP en basculement. Tester la continuité de service en simulant la panne d'un serveur. | Outils : BIND9, ISC Kea DHCP, Chrony, machines virtuelles Linux, dig et Wireshark pour les tests. | Livrables : Plan d'adressage, fichiers de zone et de configuration commentés, rapport de tests de basculement.$$,
    2026, $$Réseaux & Systèmes$$, $$Ouagadougou$$,
    NULL, NULL, $$PUBLIE$$,
    $$École Polytechnique de Ouagadougou (EPO)$$, NULL, NULL, $$Ing. KAFANDO Alassane$$,
    TRUE, NOW(), NOW(),
    $$STANDARD$$, $$/assets/projets/epo-02.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Thème 2 : Services réseau d'infrastructure en haute disponibilité : DNS, DHCP et NTP$$);

INSERT INTO projet (
    titre, type, resume, annee, domaine, ville,
    chemin_pdf, taille_pdf, statut,
    auteur_nom, auteur_email, auteur_telephone, encadrant,
    consentement_contact, date_creation, date_publication,
    niveau_complexite, image_couverture
)
SELECT
    $$Thème 3 : Supervision d'un système d'information : disponibilité, performances et alertes$$,
    $$PFA$$,
    $$Mettre en place la supervision de serveurs, de services et d'équipements réseau (SNMP, agents), construire des tableaux de bord et définir des seuils d'alerte envoyés par messagerie. Proposer des indicateurs de disponibilité pour la direction. | Outils : Zabbix ou Prometheus + Grafana, SNMP, routeurs virtuels sous GNS3. | Livrables : Plateforme de supervision opérationnelle, tableaux de bord, matrice des alertes et des seuils.$$,
    2026, $$Réseaux & Systèmes$$, $$Ouagadougou$$,
    NULL, NULL, $$PUBLIE$$,
    $$École Polytechnique de Ouagadougou (EPO)$$, NULL, NULL, $$Ing. KAFANDO Alassane$$,
    TRUE, NOW(), NOW(),
    $$STANDARD$$, $$/assets/projets/epo-03.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Thème 3 : Supervision d'un système d'information : disponibilité, performances et alertes$$);

INSERT INTO projet (
    titre, type, resume, annee, domaine, ville,
    chemin_pdf, taille_pdf, statut,
    auteur_nom, auteur_email, auteur_telephone, encadrant,
    consentement_contact, date_creation, date_publication,
    niveau_complexite, image_couverture
)
SELECT
    $$Thème 4 : Centralisation et analyse des journaux d'un système d'information$$,
    $$PFE$$,
    $$Collecter les journaux des serveurs Linux, Windows et du pare-feu sur une plateforme centrale, les normaliser et construire des recherches et tableaux de bord. Détecter des événements significatifs (échecs d'authentification répétés, élévation de privilèges, arrêt de service). | Outils : rsyslog, Graylog ou Elastic Stack (ELK), Winlogbeat, machines virtuelles. | Livrables : Architecture de collecte, tableaux de bord, cas de détection documentés et politique de rétention.$$,
    2026, $$Réseaux & Systèmes$$, $$Ouagadougou$$,
    NULL, NULL, $$PUBLIE$$,
    $$École Polytechnique de Ouagadougou (EPO)$$, NULL, NULL, $$Ing. KAFANDO Alassane$$,
    TRUE, NOW(), NOW(),
    $$AVANCE$$, $$/assets/projets/epo-04.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Thème 4 : Centralisation et analyse des journaux d'un système d'information$$);

INSERT INTO projet (
    titre, type, resume, annee, domaine, ville,
    chemin_pdf, taille_pdf, statut,
    auteur_nom, auteur_email, auteur_telephone, encadrant,
    consentement_contact, date_creation, date_publication,
    niveau_complexite, image_couverture
)
SELECT
    $$Thème 5 : Automatisation de l'administration avec l'infrastructure en tant que code$$,
    $$PFA$$,
    $$Écrire des rôles d'automatisation pour installer et configurer un parc de serveurs (utilisateurs, mises à jour, serveur web, base de données, pare-feu local). Démontrer la reproductibilité en reconstruisant l'environnement complet à partir du dépôt. | Outils : Ansible, Vagrant, Git, machines virtuelles Linux. | Livrables : Dépôt Git structuré (inventaire, rôles, playbooks), démonstration de redéploiement, guide d'utilisation.$$,
    2026, $$Réseaux & Systèmes$$, $$Ouagadougou$$,
    NULL, NULL, $$PUBLIE$$,
    $$École Polytechnique de Ouagadougou (EPO)$$, NULL, NULL, $$Ing. KAFANDO Alassane$$,
    TRUE, NOW(), NOW(),
    $$STANDARD$$, $$/assets/projets/epo-05.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Thème 5 : Automatisation de l'administration avec l'infrastructure en tant que code$$);

INSERT INTO projet (
    titre, type, resume, annee, domaine, ville,
    chemin_pdf, taille_pdf, statut,
    auteur_nom, auteur_email, auteur_telephone, encadrant,
    consentement_contact, date_creation, date_publication,
    niveau_complexite, image_couverture
)
SELECT
    $$Thème 6 : Conteneurisation et orchestration d'une application web multi-tiers$$,
    $$PFE$$,
    $$Conteneuriser une application composée d'un frontal, d'une API et d'une base de données, puis la déployer sur un cluster Kubernetes léger avec répartition de charge, volumes persistants et mise à l'échelle automatique. Comparer avec un déploiement classique sur machines virtuelles. | Outils : Docker, Docker Compose, k3s ou Minikube, kubectl, Helm. | Livrables : Fichiers Dockerfile et manifestes Kubernetes, démonstration de mise à l'échelle et de mise à jour sans interruption.$$,
    2026, $$Réseaux & Systèmes$$, $$Ouagadougou$$,
    NULL, NULL, $$PUBLIE$$,
    $$École Polytechnique de Ouagadougou (EPO)$$, NULL, NULL, $$Ing. KAFANDO Alassane$$,
    TRUE, NOW(), NOW(),
    $$AVANCE$$, $$/assets/projets/epo-06.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Thème 6 : Conteneurisation et orchestration d'une application web multi-tiers$$);

INSERT INTO projet (
    titre, type, resume, annee, domaine, ville,
    chemin_pdf, taille_pdf, statut,
    auteur_nom, auteur_email, auteur_telephone, encadrant,
    consentement_contact, date_creation, date_publication,
    niveau_complexite, image_couverture
)
SELECT
    $$Thème 7 : Conception et sécurisation d'un réseau d'entreprise segmenté$$,
    $$PFE$$,
    $$Concevoir l'architecture d'un site d'entreprise : VLAN par service, routage inter-VLAN, DMZ pour les serveurs publics et pare-feu périmétrique avec filtrage, NAT et proxy. Valider la politique de flux par des tests de connectivité. | Outils : GNS3 ou EVE-NG, commutateurs et routeurs virtuels, pfSense ou OPNsense. | Livrables : Topologie de plan d'adressage, matrice des flux, configurations des équipements, rapport de tests.$$,
    2026, $$Réseaux & Systèmes$$, $$Ouagadougou$$,
    NULL, NULL, $$PUBLIE$$,
    $$École Polytechnique de Ouagadougou (EPO)$$, NULL, NULL, $$Ing. KAFANDO Alassane$$,
    TRUE, NOW(), NOW(),
    $$AVANCE$$, $$/assets/projets/epo-07.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Thème 7 : Conception et sécurisation d'un réseau d'entreprise segmenté$$);

INSERT INTO projet (
    titre, type, resume, annee, domaine, ville,
    chemin_pdf, taille_pdf, statut,
    auteur_nom, auteur_email, auteur_telephone, encadrant,
    consentement_contact, date_creation, date_publication,
    niveau_complexite, image_couverture
)
SELECT
    $$Thème 8 : Interconnexion de sites et accès distant sécurisé par VPN$$,
    $$PFA$$,
    $$Relier deux sites distants par un tunnel site-à-site et offrir aux employés nomades un accès distant authentifié. Comparer les solutions sur la sécurité, les performances mesurées et la facilité d'administration. | Outils : WireGuard, OpenVPN, strongSwan (IPsec), GNS3 ou machines virtuelles, iperf3. | Livrables : Maquette multi-sites, configurations commentées, tableau comparatif des solutions VPN.$$,
    2026, $$Réseaux & Systèmes$$, $$Ouagadougou$$,
    NULL, NULL, $$PUBLIE$$,
    $$École Polytechnique de Ouagadougou (EPO)$$, NULL, NULL, $$Ing. KAFANDO Alassane$$,
    TRUE, NOW(), NOW(),
    $$INTERMEDIAIRE$$, $$/assets/projets/epo-08.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Thème 8 : Interconnexion de sites et accès distant sécurisé par VPN$$);

INSERT INTO projet (
    titre, type, resume, annee, domaine, ville,
    chemin_pdf, taille_pdf, statut,
    auteur_nom, auteur_email, auteur_telephone, encadrant,
    consentement_contact, date_creation, date_publication,
    niveau_complexite, image_couverture
)
SELECT
    $$Thème 9 : Sauvegarde, restauration et plan de reprise d'activité$$,
    $$PFA$$,
    $$Définir une politique de sauvegarde (règle 3-2-1, RPO, RTO) pour des serveurs de fichiers, de bases de données et des machines virtuelles. Mettre en œuvre les sauvegardes automatisées, réaliser des restaurations chronométrées et rédiger le plan de reprise. | Outils : Proxmox Backup Server, BorgBackup ou Bacula, MariaDB, scripts shell. | Livrables : Politique de sauvegarde, procédures de restauration testées, plan de reprise d'activité rédigé.$$,
    2026, $$Réseaux & Systèmes$$, $$Ouagadougou$$,
    NULL, NULL, $$PUBLIE$$,
    $$École Polytechnique de Ouagadougou (EPO)$$, NULL, NULL, $$Ing. KAFANDO Alassane$$,
    TRUE, NOW(), NOW(),
    $$STANDARD$$, $$/assets/projets/epo-09.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Thème 9 : Sauvegarde, restauration et plan de reprise d'activité$$);

INSERT INTO projet (
    titre, type, resume, annee, domaine, ville,
    chemin_pdf, taille_pdf, statut,
    auteur_nom, auteur_email, auteur_telephone, encadrant,
    consentement_contact, date_creation, date_publication,
    niveau_complexite, image_couverture
)
SELECT
    $$Thème 10 : Durcissement et audit de conformité de serveurs Linux et Windows$$,
    $$PFE$$,
    $$Auditer des serveurs installés par défaut au regard des référentiels CIS et ANSSI, appliquer les mesures de durcissement (comptes, services, SSH, journalisation, pare-feu) puis mesurer l'écart avant et après. Automatiser une partie des corrections. | Outils : Lynis, OpenSCAP, Wazuh, référentiels CIS Benchmarks et guides ANSSI. | Livrables : Rapports d'audit avant et après, liste des mesures appliquées, scripts de durcissement.$$,
    2026, $$Réseaux & Systèmes$$, $$Ouagadougou$$,
    NULL, NULL, $$PUBLIE$$,
    $$École Polytechnique de Ouagadougou (EPO)$$, NULL, NULL, $$Ing. KAFANDO Alassane$$,
    TRUE, NOW(), NOW(),
    $$AVANCE$$, $$/assets/projets/epo-10.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Thème 10 : Durcissement et audit de conformité de serveurs Linux et Windows$$);

INSERT INTO projet (
    titre, type, resume, annee, domaine, ville,
    chemin_pdf, taille_pdf, statut,
    auteur_nom, auteur_email, auteur_telephone, encadrant,
    consentement_contact, date_creation, date_publication,
    niveau_complexite, image_couverture
)
SELECT
    $$Thème 11 : Automatisation de la configuration d'un parc réseau multi-constructeurs avec Python et Netmiko$$,
    $$PFA$$,
    $$Développer un outil Python qui lit un inventaire YAML, se connecte en SSH aux équipements, sauvegarde leurs configurations horodatées et déploie en masse des VLAN et des comptes à partir de modèles Jinja2. Gérer les erreurs de connexion, paralléliser l'exécution et produire un rapport. | Outils : Python 3, Netmiko, Jinja2, TextFSM, GNS3 ou EVE-NG avec routeurs virtuels (Cisco IOSv, VyOS, Arista vEOS) ou bacs à sable gratuits Cisco DevNet. | Livrables : Code source versionné sur GitHub, modèles de configuration, sauvegardes, rapport d'exécution et guide d'utilisation.$$,
    2026, $$Réseaux & Systèmes$$, $$Ouagadougou$$,
    NULL, NULL, $$PUBLIE$$,
    $$École Polytechnique de Ouagadougou (EPO)$$, NULL, NULL, $$Ing. KAFANDO Alassane$$,
    TRUE, NOW(), NOW(),
    $$STANDARD$$, $$/assets/projets/epo-11.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Thème 11 : Automatisation de la configuration d'un parc réseau multi-constructeurs avec Python et Netmiko$$);

INSERT INTO projet (
    titre, type, resume, annee, domaine, ville,
    chemin_pdf, taille_pdf, statut,
    auteur_nom, auteur_email, auteur_telephone, encadrant,
    consentement_contact, date_creation, date_publication,
    niveau_complexite, image_couverture
)
SELECT
    $$Thème 12 : Gestion de configuration multi-constructeurs et détection de dérive avec NAPALM$$,
    $$PFA$$,
    $$Collecter l'état des équipements par les fonctions normalisées de NAPALM (faits, interfaces, voisins LLDP, sessions BGP) et comparer la configuration en service à une configuration de référence. Appliquer les corrections avec affichage des différences, validation et retour arrière, puis produire un rapport de conformité. | Outils : Python, NAPALM, Nornir, GNS3 ou EVE-NG, bacs à sable Cisco DevNet. | Livrables : Scripts commentés, configurations de référence, rapports de dérive, démonstration de retour arrière.$$,
    2026, $$Réseaux & Systèmes$$, $$Ouagadougou$$,
    NULL, NULL, $$PUBLIE$$,
    $$École Polytechnique de Ouagadougou (EPO)$$, NULL, NULL, $$Ing. KAFANDO Alassane$$,
    TRUE, NOW(), NOW(),
    $$INTERMEDIAIRE$$, $$/assets/projets/epo-12.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Thème 12 : Gestion de configuration multi-constructeurs et détection de dérive avec NAPALM$$);

INSERT INTO projet (
    titre, type, resume, annee, domaine, ville,
    chemin_pdf, taille_pdf, statut,
    auteur_nom, auteur_email, auteur_telephone, encadrant,
    consentement_contact, date_creation, date_publication,
    niveau_complexite, image_couverture
)
SELECT
    $$Thème 13 : Provisionnement d'une infrastructure avec Terraform et configuration avec Ansible$$,
    $$PFE$$,
    $$Décrire en code (HCL) les réseaux, machines virtuelles ou conteneurs d'une infrastructure web à trois tiers, les créer avec Terraform, puis transmettre l'inventaire produit à Ansible pour la configuration. Démontrer la création, la modification et la destruction complètes de l'environnement. | Outils : Terraform (fournisseurs Proxmox, libvirt ou Docker), Ansible, Git. | Livrables : Code Terraform organisé en modules, gestion du fichier d'état, playbooks, démonstration du cycle de vie complet.$$,
    2026, $$Réseaux & Systèmes$$, $$Ouagadougou$$,
    NULL, NULL, $$PUBLIE$$,
    $$École Polytechnique de Ouagadougou (EPO)$$, NULL, NULL, $$Ing. KAFANDO Alassane$$,
    TRUE, NOW(), NOW(),
    $$AVANCE$$, $$/assets/projets/epo-13.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Thème 13 : Provisionnement d'une infrastructure avec Terraform et configuration avec Ansible$$);

INSERT INTO projet (
    titre, type, resume, annee, domaine, ville,
    chemin_pdf, taille_pdf, statut,
    auteur_nom, auteur_email, auteur_telephone, encadrant,
    consentement_contact, date_creation, date_publication,
    niveau_complexite, image_couverture
)
SELECT
    $$Thème 14 : Source de vérité réseau et automatisation par API REST$$,
    $$PFE$$,
    $$Déployer NetBox comme source de vérité (sites, équipements, adresses IP, VLAN) et l'alimenter par son API REST en Python. Générer automatiquement les configurations à partir de ses données, puis lire et modifier la configuration d'un routeur par RESTCONF. | Outils : NetBox sous Docker, Python (requests, pynetbox), RESTCONF et modèles YANG, Postman, routeur IOS XE en bac à sable Cisco DevNet. | Livrables : Instance NetBox renseignée, scripts d'import et de génération, collection Postman documentée.$$,
    2026, $$Réseaux & Systèmes$$, $$Ouagadougou$$,
    NULL, NULL, $$PUBLIE$$,
    $$École Polytechnique de Ouagadougou (EPO)$$, NULL, NULL, $$Ing. KAFANDO Alassane$$,
    TRUE, NOW(), NOW(),
    $$AVANCE$$, $$/assets/projets/epo-14.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Thème 14 : Source de vérité réseau et automatisation par API REST$$);

INSERT INTO projet (
    titre, type, resume, annee, domaine, ville,
    chemin_pdf, taille_pdf, statut,
    auteur_nom, auteur_email, auteur_telephone, encadrant,
    consentement_contact, date_creation, date_publication,
    niveau_complexite, image_couverture
)
SELECT
    $$Thème 15 : Chaîne d'intégration et de déploiement continus (CI/CD) pour l'infrastructure réseau$$,
    $$PFA$$,
    $$Placer la configuration du réseau sous forme de code dans un dépôt GitHub, avec un flux de travail par branches et demandes de fusion (pull requests). Construire un pipeline qui vérifie la syntaxe, simule le changement, déploie après approbation, contrôle l'état du réseau et revient en arrière en cas d'échec. | Outils : Git, GitHub, GitHub Actions avec exécuteur auto-hébergé, Ansible, yamllint, ansible-lint, pytest. | Livrables : Dépôt structuré, fichiers de pipeline, démonstration d'un changement complet de la pull request jusqu'au déploiement.$$,
    2026, $$Réseaux & Systèmes$$, $$Ouagadougou$$,
    NULL, NULL, $$PUBLIE$$,
    $$École Polytechnique de Ouagadougou (EPO)$$, NULL, NULL, $$Ing. KAFANDO Alassane$$,
    TRUE, NOW(), NOW(),
    $$INTERMEDIAIRE$$, $$/assets/projets/epo-15.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Thème 15 : Chaîne d'intégration et de déploiement continus (CI/CD) pour l'infrastructure réseau$$);

INSERT INTO projet (
    titre, type, resume, annee, domaine, ville,
    chemin_pdf, taille_pdf, statut,
    auteur_nom, auteur_email, auteur_telephone, encadrant,
    consentement_contact, date_creation, date_publication,
    niveau_complexite, image_couverture
)
SELECT
    $$Thème 16 : Tests automatisés et validation des changements réseau$$,
    $$PFA$$,
    $$Écrire une batterie de tests qui vérifie l'état attendu du réseau (interfaces actives, voisinages OSPF ou BGP, joignabilité, VLAN) avant et après chaque changement. Analyser hors ligne les configurations pour détecter les erreurs avant déploiement, puis intégrer les tests dans un pipeline CI. | Outils : Python, pytest, NAPALM (fonction validate), Batfish, GitHub Actions. | Livrables : Suite de tests, rapports avant et après changement, intégration dans le pipeline.$$,
    2026, $$Réseaux & Systèmes$$, $$Ouagadougou$$,
    NULL, NULL, $$PUBLIE$$,
    $$École Polytechnique de Ouagadougou (EPO)$$, NULL, NULL, $$Ing. KAFANDO Alassane$$,
    TRUE, NOW(), NOW(),
    $$INTERMEDIAIRE$$, $$/assets/projets/epo-16.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Thème 16 : Tests automatisés et validation des changements réseau$$);

-- Mettre une image par défaut pour les éventuels projets existants sans image
UPDATE projet SET image_couverture = $$/assets/projets/default.svg$$ WHERE image_couverture IS NULL;
