#!/usr/bin/env bash
set -euo pipefail

MIG="backend/src/main/resources/db/migration/V2__seed_epo_themes.sql"

echo "==> Création de la migration Flyway V2 (16 projets tutorés EPO)"

cat << 'SQL' > "$MIG"
-- ============================================================
-- FasoRelais - Migration V2 : intégration des 16 projets tutorés EPO
-- Module : Administration réseaux et systèmes (BAC+4 GI)
-- Année académique : 2026-2027
-- ============================================================

INSERT INTO structure (nom, type, ville, contact, consentement_affichage_coordonnees)
SELECT
    $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$,
    $$Établissement d'enseignement supérieur$$,
    $$Ouagadougou$$,
    $$Ing. KAFANDO Alassane — Module Administration réseaux et systèmes (BAC+4)$$,
    TRUE
WHERE NOT EXISTS (
    SELECT 1 FROM structure
    WHERE nom = $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$
);

INSERT INTO besoin (
    titre, probleme, lieu, contraintes, statut, code_suivi,
    structure_id, date_creation, date_verification
)
VALUES
(
    $$Thème 1 : Annuaire centralisé et authentification unique dans un parc hétérogène Windows / Linux$$,
    $$Déployer un contrôleur de domaine, créer l'arborescence des unités d'organisation, des groupes et des comptes, puis définir des stratégies de groupe (mots de passe, verrouillage, mappage de lecteurs). Intégrer des postes Windows et Linux au domaine et mettre en place l'authentification unique Kerberos.$$,
    $$Ouagadougou (EPO) / Environnement virtualisé$$,
    $$Niveau : BAC+4 Génie Informatique | Module : Administration réseaux et systèmes | Année : 2026-2027 | Outils : Windows Server (version d'évaluation) ou Samba AD / FreeIPA, VirtualBox ou Proxmox VE, SSSD. | Livrables : Maquette fonctionnelle, schéma de l'annuaire, stratégies de groupe documentées, procédure d'intégration des postes.$$,
    $$VERIFIE_OUVERT$$, $$EPO-2026-01$$,
    (SELECT id FROM structure WHERE nom = $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$ LIMIT 1),
    NOW(), NOW()
),
(
    $$Thème 2 : Services réseau d'infrastructure en haute disponibilité : DNS, DHCP et NTP$$,
    $$Concevoir le plan d'adressage et la zone DNS d'une entreprise fictive, déployer deux serveurs DNS maître/esclave avec DNSSEC et un DHCP en basculement. Tester la continuité de service en simulant la panne d'un serveur.$$,
    $$Ouagadougou (EPO) / Environnement virtualisé$$,
    $$Niveau : BAC+4 Génie Informatique | Module : Administration réseaux et systèmes | Année : 2026-2027 | Outils : BIND9, ISC Kea DHCP, Chrony, machines virtuelles Linux, dig et Wireshark pour les tests. | Livrables : Plan d'adressage, fichiers de zone et de configuration commentés, rapport de tests de basculement.$$,
    $$VERIFIE_OUVERT$$, $$EPO-2026-02$$,
    (SELECT id FROM structure WHERE nom = $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$ LIMIT 1),
    NOW(), NOW()
),
(
    $$Thème 3 : Supervision d'un système d'information : disponibilité, performances et alertes$$,
    $$Mettre en place la supervision de serveurs, de services et d'équipements réseau (SNMP, agents), construire des tableaux de bord et définir des seuils d'alerte envoyés par messagerie. Proposer des indicateurs de disponibilité pour la direction.$$,
    $$Ouagadougou (EPO) / Environnement virtualisé$$,
    $$Niveau : BAC+4 Génie Informatique | Module : Administration réseaux et systèmes | Année : 2026-2027 | Outils : Zabbix ou Prometheus + Grafana, SNMP, routeurs virtuels sous GNS3. | Livrables : Plateforme de supervision opérationnelle, tableaux de bord, matrice des alertes et des seuils.$$,
    $$VERIFIE_OUVERT$$, $$EPO-2026-03$$,
    (SELECT id FROM structure WHERE nom = $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$ LIMIT 1),
    NOW(), NOW()
),
(
    $$Thème 4 : Centralisation et analyse des journaux d'un système d'information$$,
    $$Collecter les journaux des serveurs Linux, Windows et du pare-feu sur une plateforme centrale, les normaliser et construire des recherches et tableaux de bord. Détecter des événements significatifs (échecs d'authentification répétés, élévation de privilèges, arrêt de service).$$,
    $$Ouagadougou (EPO) / Environnement virtualisé$$,
    $$Niveau : BAC+4 Génie Informatique | Module : Administration réseaux et systèmes | Année : 2026-2027 | Outils : rsyslog, Graylog ou Elastic Stack (ELK), Winlogbeat, machines virtuelles. | Livrables : Architecture de collecte, tableaux de bord, cas de détection documentés et politique de rétention.$$,
    $$VERIFIE_OUVERT$$, $$EPO-2026-04$$,
    (SELECT id FROM structure WHERE nom = $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$ LIMIT 1),
    NOW(), NOW()
),
(
    $$Thème 5 : Automatisation de l'administration avec l'infrastructure en tant que code$$,
    $$Écrire des rôles d'automatisation pour installer et configurer un parc de serveurs (utilisateurs, mises à jour, serveur web, base de données, pare-feu local). Démontrer la reproductibilité en reconstruisant l'environnement complet à partir du dépôt.$$,
    $$Ouagadougou (EPO) / Environnement virtualisé$$,
    $$Niveau : BAC+4 Génie Informatique | Module : Administration réseaux et systèmes | Année : 2026-2027 | Outils : Ansible, Vagrant, Git, machines virtuelles Linux. | Livrables : Dépôt Git structuré (inventaire, rôles, playbooks), démonstration de redéploiement, guide d'utilisation.$$,
    $$VERIFIE_OUVERT$$, $$EPO-2026-05$$,
    (SELECT id FROM structure WHERE nom = $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$ LIMIT 1),
    NOW(), NOW()
),
(
    $$Thème 6 : Conteneurisation et orchestration d'une application web multi-tiers$$,
    $$Conteneuriser une application composée d'un frontal, d'une API et d'une base de données, puis la déployer sur un cluster Kubernetes léger avec répartition de charge, volumes persistants et mise à l'échelle automatique. Comparer avec un déploiement classique sur machines virtuelles.$$,
    $$Ouagadougou (EPO) / Environnement virtualisé$$,
    $$Niveau : BAC+4 Génie Informatique | Module : Administration réseaux et systèmes | Année : 2026-2027 | Outils : Docker, Docker Compose, k3s ou Minikube, kubectl, Helm. | Livrables : Fichiers Dockerfile et manifestes Kubernetes, démonstration de mise à l'échelle et de mise à jour sans interruption.$$,
    $$VERIFIE_OUVERT$$, $$EPO-2026-06$$,
    (SELECT id FROM structure WHERE nom = $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$ LIMIT 1),
    NOW(), NOW()
),
(
    $$Thème 7 : Conception et sécurisation d'un réseau d'entreprise segmenté$$,
    $$Concevoir l'architecture d'un site d'entreprise : VLAN par service, routage inter-VLAN, DMZ pour les serveurs publics et pare-feu périmétrique avec filtrage, NAT et proxy. Valider la politique de flux par des tests de connectivité.$$,
    $$Ouagadougou (EPO) / Environnement virtualisé$$,
    $$Niveau : BAC+4 Génie Informatique | Module : Administration réseaux et systèmes | Année : 2026-2027 | Outils : GNS3 ou EVE-NG, commutateurs et routeurs virtuels, pfSense ou OPNsense. | Livrables : Topologie de plan d'adressage, matrice des flux, configurations des équipements, rapport de tests.$$,
    $$VERIFIE_OUVERT$$, $$EPO-2026-07$$,
    (SELECT id FROM structure WHERE nom = $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$ LIMIT 1),
    NOW(), NOW()
),
(
    $$Thème 8 : Interconnexion de sites et accès distant sécurisé par VPN$$,
    $$Relier deux sites distants par un tunnel site-à-site et offrir aux employés nomades un accès distant authentifié. Comparer les solutions sur la sécurité, les performances mesurées et la facilité d'administration.$$,
    $$Ouagadougou (EPO) / Environnement virtualisé$$,
    $$Niveau : BAC+4 Génie Informatique | Module : Administration réseaux et systèmes | Année : 2026-2027 | Outils : WireGuard, OpenVPN, strongSwan (IPsec), GNS3 ou machines virtuelles, iperf3. | Livrables : Maquette multi-sites, configurations commentées, tableau comparatif des solutions VPN.$$,
    $$VERIFIE_OUVERT$$, $$EPO-2026-08$$,
    (SELECT id FROM structure WHERE nom = $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$ LIMIT 1),
    NOW(), NOW()
),
(
    $$Thème 9 : Sauvegarde, restauration et plan de reprise d'activité$$,
    $$Définir une politique de sauvegarde (règle 3-2-1, RPO, RTO) pour des serveurs de fichiers, de bases de données et des machines virtuelles. Mettre en œuvre les sauvegardes automatisées, réaliser des restaurations chronométrées et rédiger le plan de reprise.$$,
    $$Ouagadougou (EPO) / Environnement virtualisé$$,
    $$Niveau : BAC+4 Génie Informatique | Module : Administration réseaux et systèmes | Année : 2026-2027 | Outils : Proxmox Backup Server, BorgBackup ou Bacula, MariaDB, scripts shell. | Livrables : Politique de sauvegarde, procédures de restauration testées, plan de reprise d'activité rédigé.$$,
    $$VERIFIE_OUVERT$$, $$EPO-2026-09$$,
    (SELECT id FROM structure WHERE nom = $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$ LIMIT 1),
    NOW(), NOW()
),
(
    $$Thème 10 : Durcissement et audit de conformité de serveurs Linux et Windows$$,
    $$Auditer des serveurs installés par défaut au regard des référentiels CIS et ANSSI, appliquer les mesures de durcissement (comptes, services, SSH, journalisation, pare-feu) puis mesurer l'écart avant et après. Automatiser une partie des corrections.$$,
    $$Ouagadougou (EPO) / Environnement virtualisé$$,
    $$Niveau : BAC+4 Génie Informatique | Module : Administration réseaux et systèmes | Année : 2026-2027 | Outils : Lynis, OpenSCAP, Wazuh, référentiels CIS Benchmarks et guides ANSSI. | Livrables : Rapports d'audit avant et après, liste des mesures appliquées, scripts de durcissement.$$,
    $$VERIFIE_OUVERT$$, $$EPO-2026-10$$,
    (SELECT id FROM structure WHERE nom = $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$ LIMIT 1),
    NOW(), NOW()
),
(
    $$Thème 11 : Automatisation de la configuration d'un parc réseau multi-constructeurs avec Python et Netmiko$$,
    $$Développer un outil Python qui lit un inventaire YAML, se connecte en SSH aux équipements, sauvegarde leurs configurations horodatées et déploie en masse des VLAN et des comptes à partir de modèles Jinja2. Gérer les erreurs de connexion, paralléliser l'exécution et produire un rapport.$$,
    $$Ouagadougou (EPO) / Environnement virtualisé ou Cisco DevNet$$,
    $$Niveau : BAC+4 Génie Informatique | Module : Administration réseaux et systèmes | Année : 2026-2027 | Outils : Python 3, Netmiko, Jinja2, TextFSM, GNS3 ou EVE-NG avec routeurs virtuels (Cisco IOSv, VyOS, Arista vEOS) ou bacs à sable gratuits Cisco DevNet. | Livrables : Code source versionné sur GitHub, modèles de configuration, sauvegardes, rapport d'exécution et guide d'utilisation.$$,
    $$VERIFIE_OUVERT$$, $$EPO-2026-11$$,
    (SELECT id FROM structure WHERE nom = $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$ LIMIT 1),
    NOW(), NOW()
),
(
    $$Thème 12 : Gestion de configuration multi-constructeurs et détection de dérive avec NAPALM$$,
    $$Collecter l'état des équipements par les fonctions normalisées de NAPALM (faits, interfaces, voisins LLDP, sessions BGP) et comparer la configuration en service à une configuration de référence. Appliquer les corrections avec affichage des différences, validation et retour arrière, puis produire un rapport de conformité.$$,
    $$Ouagadougou (EPO) / Environnement virtualisé ou Cisco DevNet$$,
    $$Niveau : BAC+4 Génie Informatique | Module : Administration réseaux et systèmes | Année : 2026-2027 | Outils : Python, NAPALM, Nornir, GNS3 ou EVE-NG, bacs à sable Cisco DevNet. | Livrables : Scripts commentés, configurations de référence, rapports de dérive, démonstration de retour arrière.$$,
    $$VERIFIE_OUVERT$$, $$EPO-2026-12$$,
    (SELECT id FROM structure WHERE nom = $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$ LIMIT 1),
    NOW(), NOW()
),
(
    $$Thème 13 : Provisionnement d'une infrastructure avec Terraform et configuration avec Ansible$$,
    $$Décrire en code (HCL) les réseaux, machines virtuelles ou conteneurs d'une infrastructure web à trois tiers, les créer avec Terraform, puis transmettre l'inventaire produit à Ansible pour la configuration. Démontrer la création, la modification et la destruction complètes de l'environnement.$$,
    $$Ouagadougou (EPO) / Environnement virtualisé$$,
    $$Niveau : BAC+4 Génie Informatique | Module : Administration réseaux et systèmes | Année : 2026-2027 | Outils : Terraform (fournisseurs Proxmox, libvirt ou Docker), Ansible, Git. | Livrables : Code Terraform organisé en modules, gestion du fichier d'état, playbooks, démonstration du cycle de vie complet.$$,
    $$VERIFIE_OUVERT$$, $$EPO-2026-13$$,
    (SELECT id FROM structure WHERE nom = $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$ LIMIT 1),
    NOW(), NOW()
),
(
    $$Thème 14 : Source de vérité réseau et automatisation par API REST$$,
    $$Déployer NetBox comme source de vérité (sites, équipements, adresses IP, VLAN) et l'alimenter par son API REST en Python. Générer automatiquement les configurations à partir de ses données, puis lire et modifier la configuration d'un routeur par RESTCONF.$$,
    $$Ouagadougou (EPO) / Environnement virtualisé ou Cisco DevNet$$,
    $$Niveau : BAC+4 Génie Informatique | Module : Administration réseaux et systèmes | Année : 2026-2027 | Outils : NetBox sous Docker, Python (requests, pynetbox), RESTCONF et modèles YANG, Postman, routeur IOS XE en bac à sable Cisco DevNet. | Livrables : Instance NetBox renseignée, scripts d'import et de génération, collection Postman documentée.$$,
    $$VERIFIE_OUVERT$$, $$EPO-2026-14$$,
    (SELECT id FROM structure WHERE nom = $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$ LIMIT 1),
    NOW(), NOW()
),
(
    $$Thème 15 : Chaîne d'intégration et de déploiement continus (CI/CD) pour l'infrastructure réseau$$,
    $$Placer la configuration du réseau sous forme de code dans un dépôt GitHub, avec un flux de travail par branches et demandes de fusion (pull requests). Construire un pipeline qui vérifie la syntaxe, simule le changement, déploie après approbation, contrôle l'état du réseau et revient en arrière en cas d'échec.$$,
    $$Ouagadougou (EPO) / Dépôt GitHub + exécuteur auto-hébergé$$,
    $$Niveau : BAC+4 Génie Informatique | Module : Administration réseaux et systèmes | Année : 2026-2027 | Outils : Git, GitHub, GitHub Actions avec exécuteur auto-hébergé, Ansible, yamllint, ansible-lint, pytest. | Livrables : Dépôt structuré, fichiers de pipeline, démonstration d'un changement complet de la pull request jusqu'au déploiement.$$,
    $$VERIFIE_OUVERT$$, $$EPO-2026-15$$,
    (SELECT id FROM structure WHERE nom = $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$ LIMIT 1),
    NOW(), NOW()
),
(
    $$Thème 16 : Tests automatisés et validation des changements réseau$$,
    $$Écrire une batterie de tests qui vérifie l'état attendu du réseau (interfaces actives, voisinages OSPF ou BGP, joignabilité, VLAN) avant et après chaque changement. Analyser hors ligne les configurations pour détecter les erreurs avant déploiement, puis intégrer les tests dans un pipeline CI.$$,
    $$Ouagadougou (EPO) / Environnement virtualisé$$,
    $$Niveau : BAC+4 Génie Informatique | Module : Administration réseaux et systèmes | Année : 2026-2027 | Outils : Python, pytest, NAPALM (fonction validate), Batfish, GitHub Actions. | Livrables : Suite de tests, rapports avant et après changement, intégration dans le pipeline.$$,
    $$VERIFIE_OUVERT$$, $$EPO-2026-16$$,
    (SELECT id FROM structure WHERE nom = $$École Polytechnique de Ouagadougou (EPO) - Génie Informatique$$ LIMIT 1),
    NOW(), NOW()
)
ON CONFLICT (code_suivi) DO NOTHING;
SQL

echo "==> Migration V2 créée : $MIG"

echo "==> Packaging et exécution de Flyway..."
(cd backend && mvn -q -DskipTests package)
java -jar backend/target/api-0.0.1-SNAPSHOT.jar --spring.main.web-application-type=none

echo ""
echo "==> Vérification en base (les 16 sujets EPO) :"
PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db \
  -c "SELECT code_suivi, statut, LEFT(titre, 65) AS titre_court FROM besoin WHERE code_suivi LIKE 'EPO-2026-%' ORDER BY code_suivi;"

echo ""
echo "==> Comptage global :"
PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db \
  -c "SELECT COUNT(*) AS total_besoins_ouverts FROM besoin WHERE statut = 'VERIFIE_OUVERT';"

echo "==> Terminé : les 16 projets tutorés EPO sont insérés et visibles dans /api/besoins et l'accueil."
