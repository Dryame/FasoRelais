#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
echo "==> 1. Génération des 16 images d'arrière-plan SVG dans frontend/src/assets/projets/"

ASSETS_DIR="frontend/src/assets/projets"
mkdir -p "$ASSETS_DIR"

make_svg() {
  local file="$1"
  local c1="$2"
  local c2="$3"
  local accent="$4"
  local icon_path="$5"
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
  <circle cx="670" cy="110" r="150" fill="$accent" opacity="0.18"/>
  <circle cx="120" cy="420" r="180" fill="$accent" opacity="0.12"/>
  <g stroke="rgba(255,255,255,0.35)" stroke-width="2" fill="none">
    <line x1="90" y1="80" x2="240" y2="160"/>
    <line x1="240" y1="160" x2="420" y2="95"/>
    <line x1="420" y1="95" x2="610" y2="190"/>
    <line x1="240" y1="160" x2="310" y2="330"/>
    <line x1="610" y1="190" x2="520" y2="380"/>
  </g>
  <g fill="$accent" opacity="0.85">
    <circle cx="90" cy="80" r="9"/>
    <circle cx="240" cy="160" r="12"/>
    <circle cx="420" cy="95" r="8"/>
    <circle cx="610" cy="190" r="11"/>
    <circle cx="310" cy="330" r="7"/>
    <circle cx="520" cy="380" r="9"/>
  </g>
  <g transform="translate(520,150) scale(2.2)" fill="none" stroke="rgba(255,255,255,0.88)" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
    $icon_path
  </g>
</svg>
SVG
}

# Icônes SVG simples (paths)
ICON_SERVER='<rect x="4" y="4" width="16" height="6" rx="2"/><rect x="4" y="14" width="16" height="6" rx="2"/><circle cx="8" cy="7" r="1" fill="rgba(255,255,255,0.88)"/><circle cx="8" cy="17" r="1" fill="rgba(255,255,255,0.88)"/>'
ICON_SHIELD='<path d="M12 2l8 4v6c0 5-3.5 9-8 10-4.5-1-8-5-8-10V6l8-4z"/><path d="M9 12l2 2 4-4"/>'
ICON_NETWORK='<circle cx="12" cy="5" r="2.5"/><circle cx="5" cy="19" r="2.5"/><circle cx="19" cy="19" r="2.5"/><line x1="12" y1="7.5" x2="6.5" y2="16.5"/><line x1="12" y1="7.5" x2="17.5" y2="16.5"/><line x1="7.5" y1="19" x2="16.5" y2="19"/>'
ICON_CLOUD='<path d="M7 18h10a4 4 0 0 0 .8-7.9A5.5 5.5 0 0 0 7 9.5 4.5 4.5 0 0 0 7 18z"/>'
ICON_LOCK='<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>'
ICON_CODE='<polyline points="8 6 3 12 8 18"/><polyline points="16 6 21 12 16 18"/><line x1="13" y1="4" x2="11" y2="20"/>'
ICON_CONTAINER='<path d="M12 2l9 5v10l-9 5-9-5V7l9-5z"/><path d="M12 22V12"/><path d="M21 7l-9 5-9-5"/>'

make_svg "epo-01.svg" "#1e1b4b" "#0f766e" "#38bdf8" "$ICON_SHIELD"
make_svg "epo-02.svg" "#0c4a6e" "#0369a1" "#22d3ee" "$ICON_NETWORK"
make_svg "epo-03.svg" "#064e3b" "#047857" "#34d399" "$ICON_SERVER"
make_svg "epo-04.svg" "#1e293b" "#334155" "#f59e0b" "$ICON_SERVER"
make_svg "epo-05.svg" "#0f172a" "#1d4ed8" "#60a5fa" "$ICON_CODE"
make_svg "epo-06.svg" "#1e3a8a" "#0891b2" "#38bdf8" "$ICON_CONTAINER"
make_svg "epo-07.svg" "#14532d" "#15803d" "#86efac" "$ICON_NETWORK"
make_svg "epo-08.svg" "#3b0764" "#6d28d9" "#c084fc" "$ICON_LOCK"
make_svg "epo-09.svg" "#292524" "#57534e" "#fbbf24" "$ICON_SERVER"
make_svg "epo-10.svg" "#450a0a" "#b91c1c" "#fca5a5" "$ICON_SHIELD"
make_svg "epo-11.svg" "#0c4a6e" "#0e7490" "#67e8f9" "$ICON_CODE"
make_svg "epo-12.svg" "#312e81" "#4338ca" "#a5b4fc" "$ICON_NETWORK"
make_svg "epo-13.svg" "#164e63" "#0f766e" "#5eead4" "$ICON_CLOUD"
make_svg "epo-14.svg" "#1e1b4b" "#3730a3" "#818cf8" "$ICON_NETWORK"
make_svg "epo-15.svg" "#0f172a" "#0f766e" "#2dd4bf" "$ICON_CODE"
make_svg "epo-16.svg" "#3f1d0b" "#9a3412" "#fdba74" "$ICON_SHIELD"
make_svg "default.svg" "#0f3d3e" "#115e59" "#2dd4bf" "$ICON_NETWORK"

echo "==> 2. Inclusion du dossier src/assets dans angular.json"
node - << 'NODE'
const fs = require('fs');
const file = 'frontend/angular.json';
const json = JSON.parse(fs.readFileSync(file, 'utf8'));
const project = Object.keys(json.projects)[0];
const build = json.projects[project].architect.build;
build.options.assets = build.options.assets || [];
const hasAssets = build.options.assets.some(a => (typeof a === 'string' ? a : a.glob) === 'src/assets');
if (!hasAssets) {
  build.options.assets.push({ glob: '**/*', input: 'src/assets', output: 'assets' });
}
fs.writeFileSync(file, JSON.stringify(json, null, 2));
console.log('angular.json : src/assets inclus');
NODE

echo "==> 3. Migration Flyway V3 (colonnes + 16 projets EPO publiés dans le catalogue)"
MIG="backend/src/main/resources/db/migration/V3__epo_projets_catalogue_complexite.sql"

cat << 'SQL' > "$MIG"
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
SQL

echo "==> 4. Mise à jour du backend (entité Projet, DTO, Service, Controller)"

BASE="backend/src/main/java/com/fasorelais/api"

cat << 'JAVA' > "$BASE/projet/Projet.java"
package com.fasorelais.api.projet;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "projet")
public class Projet {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 200)
    private String titre;

    @Column(nullable = false, length = 30)
    private String type;

    @Column(columnDefinition = "TEXT")
    private String resume;

    private Integer annee;

    @Column(length = 120)
    private String domaine;

    @Column(length = 100)
    private String ville;

    @Column(name = "chemin_pdf", length = 500)
    private String cheminPdf;

    @Column(name = "taille_pdf")
    private Long taillePdf;

    @Column(nullable = false, length = 40)
    private String statut = ProjetStatut.EN_ATTENTE.name();

    @Column(name = "auteur_nom", nullable = false, length = 180)
    private String auteurNom;

    @Column(name = "auteur_email", length = 180)
    private String auteurEmail;

    @Column(name = "auteur_telephone", length = 40)
    private String auteurTelephone;

    @Column(length = 180)
    private String encadrant;

    @Column(name = "consentement_contact", nullable = false)
    private boolean consentementContact = false;

    @Column(name = "date_creation", nullable = false)
    private LocalDateTime dateCreation = LocalDateTime.now();

    @Column(name = "date_publication")
    private LocalDateTime datePublication;

    @Column(name = "niveau_complexite", nullable = false, length = 30)
    private String niveauComplexite = "INTERMEDIAIRE";

    @Column(name = "image_couverture", length = 500)
    private String imageCouverture;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getTitre() { return titre; }
    public void setTitre(String titre) { this.titre = titre; }
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    public String getResume() { return resume; }
    public void setResume(String resume) { this.resume = resume; }
    public Integer getAnnee() { return annee; }
    public void setAnnee(Integer annee) { this.annee = annee; }
    public String getDomaine() { return domaine; }
    public void setDomaine(String domaine) { this.domaine = domaine; }
    public String getVille() { return ville; }
    public void setVille(String ville) { this.ville = ville; }
    public String getCheminPdf() { return cheminPdf; }
    public void setCheminPdf(String cheminPdf) { this.cheminPdf = cheminPdf; }
    public Long getTaillePdf() { return taillePdf; }
    public void setTaillePdf(Long taillePdf) { this.taillePdf = taillePdf; }
    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }
    public String getAuteurNom() { return auteurNom; }
    public void setAuteurNom(String auteurNom) { this.auteurNom = auteurNom; }
    public String getAuteurEmail() { return auteurEmail; }
    public void setAuteurEmail(String auteurEmail) { this.auteurEmail = auteurEmail; }
    public String getAuteurTelephone() { return auteurTelephone; }
    public void setAuteurTelephone(String auteurTelephone) { this.auteurTelephone = auteurTelephone; }
    public String getEncadrant() { return encadrant; }
    public void setEncadrant(String encadrant) { this.encadrant = encadrant; }
    public boolean isConsentementContact() { return consentementContact; }
    public void setConsentementContact(boolean consentementContact) { this.consentementContact = consentementContact; }
    public LocalDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(LocalDateTime dateCreation) { this.dateCreation = dateCreation; }
    public LocalDateTime getDatePublication() { return datePublication; }
    public void setDatePublication(LocalDateTime datePublication) { this.datePublication = datePublication; }
    public String getNiveauComplexite() { return niveauComplexite; }
    public void setNiveauComplexite(String niveauComplexite) { this.niveauComplexite = niveauComplexite; }
    public String getImageCouverture() { return imageCouverture; }
    public void setImageCouverture(String imageCouverture) { this.imageCouverture = imageCouverture; }
}
JAVA

cat << 'JAVA' > "$BASE/projet/dto/ProjetResponse.java"
package com.fasorelais.api.projet.dto;

import com.fasorelais.api.projet.Projet;

import java.time.LocalDateTime;

public record ProjetResponse(
        Long id,
        String titre,
        String type,
        String resume,
        Integer annee,
        String domaine,
        String ville,
        Long taillePdf,
        boolean pdfDisponible,
        String pdfUrl,
        String statut,
        String auteurNom,
        String encadrant,
        String contactEmail,
        String contactTelephone,
        String niveauComplexite,
        String imageCouverture,
        LocalDateTime dateCreation,
        LocalDateTime datePublication
) {
    public static ProjetResponse from(Projet p) {
        boolean consent = p.isConsentementContact();
        return new ProjetResponse(
                p.getId(),
                p.getTitre(),
                p.getType(),
                p.getResume(),
                p.getAnnee(),
                p.getDomaine(),
                p.getVille(),
                p.getTaillePdf(),
                p.getCheminPdf() != null && !p.getCheminPdf().isBlank(),
                p.getCheminPdf() != null && !p.getCheminPdf().isBlank()
                        ? "/api/projets/" + p.getId() + "/pdf"
                        : null,
                p.getStatut(),
                p.getAuteurNom(),
                p.getEncadrant(),
                consent ? p.getAuteurEmail() : null,
                consent ? p.getAuteurTelephone() : null,
                p.getNiveauComplexite(),
                p.getImageCouverture() != null && !p.getImageCouverture().isBlank()
                        ? p.getImageCouverture()
                        : "/assets/projets/default.svg",
                p.getDateCreation(),
                p.getDatePublication()
        );
    }
}
JAVA

cat << 'JAVA' > "$BASE/projet/ProjetService.java"
package com.fasorelais.api.projet;

import com.fasorelais.api.admin.AdminUtilisateur;
import com.fasorelais.api.admin.AdminUtilisateurRepository;
import com.fasorelais.api.admin.JournalValidation;
import com.fasorelais.api.admin.JournalValidationRepository;
import com.fasorelais.api.common.dto.PageResponse;
import com.fasorelais.api.common.exception.ResourceNotFoundException;
import com.fasorelais.api.common.exception.ValidationException;
import com.fasorelais.api.fichier.FichierService;
import com.fasorelais.api.projet.dto.ProjetDepotRequest;
import com.fasorelais.api.projet.dto.ProjetResponse;
import jakarta.persistence.criteria.Predicate;
import org.springframework.data.domain.*;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.nio.file.Path;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Service
public class ProjetService {

    private final ProjetRepository projetRepository;
    private final FichierService fichierService;
    private final JournalValidationRepository journalRepository;
    private final AdminUtilisateurRepository adminRepository;

    public ProjetService(ProjetRepository projetRepository,
                         FichierService fichierService,
                         JournalValidationRepository journalRepository,
                         AdminUtilisateurRepository adminRepository) {
        this.projetRepository = projetRepository;
        this.fichierService = fichierService;
        this.journalRepository = journalRepository;
        this.adminRepository = adminRepository;
    }

    @Transactional
    public ProjetResponse deposer(ProjetDepotRequest request, MultipartFile pdf) {
        FichierService.StoredPdf stored = fichierService.storePdf(pdf);
        try {
            Projet p = new Projet();
            p.setTitre(request.getTitre().trim());
            p.setType(request.getType());
            p.setResume(request.getResume());
            p.setAnnee(request.getAnnee());
            p.setDomaine(request.getDomaine());
            p.setVille(request.getVille());
            p.setAuteurNom(request.getAuteurNom().trim());
            p.setAuteurEmail(request.getAuteurEmail());
            p.setAuteurTelephone(request.getAuteurTelephone());
            p.setEncadrant(request.getEncadrant());
            p.setConsentementContact(request.isConsentementContact());
            p.setCheminPdf(stored.filename());
            p.setTaillePdf(stored.size());
            p.setStatut(ProjetStatut.EN_ATTENTE.name());
            p.setNiveauComplexite("INTERMEDIAIRE");
            p.setImageCouverture("/assets/projets/default.svg");
            Projet saved = projetRepository.save(p);
            return ProjetResponse.from(saved);
        } catch (RuntimeException e) {
            fichierService.deleteQuietly(stored.filename());
            throw e;
        }
    }

    @Transactional(readOnly = true)
    public PageResponse<ProjetResponse> listerPublies(int page, int size, String q, String type,
                                                      String domaine, Integer annee, String ville,
                                                      String niveauComplexite) {
        Pageable pageable = PageRequest.of(
                Math.max(page, 0),
                Math.min(Math.max(size, 1), 50),
                Sort.by(Sort.Direction.DESC, "datePublication", "id")
        );

        Specification<Projet> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            predicates.add(cb.equal(root.get("statut"), ProjetStatut.PUBLIE.name()));

            if (q != null && !q.isBlank()) {
                String like = "%" + q.trim().toLowerCase() + "%";
                predicates.add(cb.or(
                        cb.like(cb.lower(root.get("titre")), like),
                        cb.like(cb.lower(cb.coalesce(root.get("resume"), "")), like),
                        cb.like(cb.lower(cb.coalesce(root.get("domaine"), "")), like),
                        cb.like(cb.lower(root.get("auteurNom")), like),
                        cb.like(cb.lower(cb.coalesce(root.get("encadrant"), "")), like)
                ));
            }
            if (type != null && !type.isBlank()) {
                predicates.add(cb.equal(root.get("type"), type.trim().toUpperCase()));
            }
            if (domaine != null && !domaine.isBlank()) {
                predicates.add(cb.equal(cb.lower(cb.coalesce(root.get("domaine"), "")), domaine.trim().toLowerCase()));
            }
            if (annee != null) {
                predicates.add(cb.equal(root.get("annee"), annee));
            }
            if (ville != null && !ville.isBlank()) {
                predicates.add(cb.equal(cb.lower(cb.coalesce(root.get("ville"), "")), ville.trim().toLowerCase()));
            }
            if (niveauComplexite != null && !niveauComplexite.isBlank()) {
                predicates.add(cb.equal(root.get("niveauComplexite"), niveauComplexite.trim().toUpperCase()));
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };

        Page<Projet> result = projetRepository.findAll(spec, pageable);
        return PageResponse.from(result, ProjetResponse::from);
    }

    @Transactional(readOnly = true)
    public ProjetResponse consulterPublie(Long id) {
        Projet p = projetRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Projet introuvable"));
        if (!ProjetStatut.PUBLIE.name().equals(p.getStatut())) {
            throw new ResourceNotFoundException("Projet non publié");
        }
        return ProjetResponse.from(p);
    }

    @Transactional(readOnly = true)
    public Path chargerPdfPublie(Long id) {
        Projet p = projetRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Projet introuvable"));
        if (!ProjetStatut.PUBLIE.name().equals(p.getStatut()) || p.getCheminPdf() == null) {
            throw new ResourceNotFoundException("PDF indisponible");
        }
        return fichierService.resolve(p.getCheminPdf());
    }

    @Transactional(readOnly = true)
    public PageResponse<ProjetResponse> listerEnAttente(int page, int size) {
        Pageable pageable = PageRequest.of(
                Math.max(page, 0),
                Math.min(Math.max(size, 1), 50),
                Sort.by(Sort.Direction.ASC, "dateCreation", "id")
        );
        Page<Projet> result = projetRepository.findByStatut(ProjetStatut.EN_ATTENTE.name(), pageable);
        return PageResponse.from(result, ProjetResponse::from);
    }

    @Transactional
    public ProjetResponse valider(Long id, String adminEmail) {
        Projet p = projetRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Projet introuvable"));
        if (!ProjetStatut.EN_ATTENTE.name().equals(p.getStatut())) {
            throw new ValidationException("Seul un projet EN_ATTENTE peut être validé.");
        }
        p.setStatut(ProjetStatut.PUBLIE.name());
        p.setDatePublication(LocalDateTime.now());
        projetRepository.save(p);
        enregistrerJournal("PROJET", p.getId(), "VALIDE", null, adminEmail);
        return ProjetResponse.from(p);
    }

    @Transactional
    public ProjetResponse refuser(Long id, String motif, String adminEmail) {
        if (motif == null || motif.isBlank()) {
            throw new ValidationException("Le motif de refus est obligatoire.");
        }
        Projet p = projetRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Projet introuvable"));
        if (!ProjetStatut.EN_ATTENTE.name().equals(p.getStatut())) {
            throw new ValidationException("Seul un projet EN_ATTENTE peut être refusé.");
        }
        p.setStatut(ProjetStatut.REFUSE.name());
        projetRepository.save(p);
        enregistrerJournal("PROJET", p.getId(), "REFUSE", motif.trim(), adminEmail);
        return ProjetResponse.from(p);
    }

    private void enregistrerJournal(String typeElement, Long idElement, String action, String motif, String adminEmail) {
        AdminUtilisateur admin = adminRepository.findByEmail(adminEmail)
                .orElseThrow(() -> new ValidationException("Administrateur introuvable."));
        JournalValidation j = new JournalValidation();
        j.setTypeElement(typeElement);
        j.setIdElement(idElement);
        j.setAction(action);
        j.setMotif(motif);
        j.setAdminId(admin.getId());
        journalRepository.save(j);
    }
}
JAVA

cat << 'JAVA' > "$BASE/projet/ProjetController.java"
package com.fasorelais.api.projet;

import com.fasorelais.api.common.dto.PageResponse;
import com.fasorelais.api.projet.dto.ProjetDepotRequest;
import com.fasorelais.api.projet.dto.ProjetResponse;
import jakarta.validation.Valid;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.nio.file.Path;

@RestController
@RequestMapping("/api/projets")
public class ProjetController {

    private final ProjetService projetService;

    public ProjetController(ProjetService projetService) {
        this.projetService = projetService;
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public ProjetResponse deposer(@Valid @ModelAttribute ProjetDepotRequest request,
                                  @RequestPart("pdf") MultipartFile pdf) {
        return projetService.deposer(request, pdf);
    }

    @GetMapping
    public PageResponse<ProjetResponse> lister(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) String q,
            @RequestParam(required = false) String type,
            @RequestParam(required = false) String domaine,
            @RequestParam(required = false) Integer annee,
            @RequestParam(required = false) String ville,
            @RequestParam(required = false) String niveauComplexite) {
        return projetService.listerPublies(page, size, q, type, domaine, annee, ville, niveauComplexite);
    }

    @GetMapping("/{id}")
    public ProjetResponse consulter(@PathVariable Long id) {
        return projetService.consulterPublie(id);
    }

    @GetMapping("/{id}/pdf")
    public ResponseEntity<Resource> telechargerPdf(@PathVariable Long id) {
        Path path = projetService.chargerPdfPublie(id);
        Resource resource = new FileSystemResource(path);
        return ResponseEntity.ok()
                .contentType(MediaType.APPLICATION_PDF)
                .header(HttpHeaders.CONTENT_DISPOSITION,
                        "inline; filename=\"projet-" + id + ".pdf\"")
                .body(resource);
    }
}
JAVA

echo "==> 5. Mise à jour du modèle et service Angular + styles cartes avec image de fond"

FE="frontend/src/app"

cat << 'TS' > "$FE/core/models/projet.model.ts"
export interface Projet {
  id: number;
  titre: string;
  type: 'PFE' | 'PFA' | 'RECHERCHE' | string;
  resume?: string | null;
  annee?: number | null;
  domaine?: string | null;
  ville?: string | null;
  taillePdf?: number | null;
  pdfDisponible: boolean;
  pdfUrl?: string | null;
  statut: string;
  auteurNom: string;
  encadrant?: string | null;
  contactEmail?: string | null;
  contactTelephone?: string | null;
  niveauComplexite?: 'STANDARD' | 'INTERMEDIAIRE' | 'AVANCE' | string | null;
  imageCouverture?: string | null;
  dateCreation?: string | null;
  datePublication?: string | null;
}
TS

cat << 'TS' > "$FE/core/services/projet.service.ts"
import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { PageResponse } from '../models/api.model';
import { Projet } from '../models/projet.model';

export interface ProjetFiltres {
  page?: number;
  size?: number;
  q?: string;
  type?: string;
  domaine?: string;
  annee?: number | null;
  ville?: string;
  niveauComplexite?: string;
}

@Injectable({ providedIn: 'root' })
export class ProjetService {
  constructor(private http: HttpClient) {}

  listerPublies(filtres: ProjetFiltres = {}): Observable<PageResponse<Projet>> {
    let params = new HttpParams();
    Object.entries(filtres).forEach(([k, v]) => {
      if (v !== undefined && v !== null && v !== '') {
        params = params.set(k, String(v));
      }
    });
    return this.http.get<PageResponse<Projet>>(`${environment.apiUrl}/projets`, { params });
  }

  consulterPublie(id: number): Observable<Projet> {
    return this.http.get<Projet>(`${environment.apiUrl}/projets/${id}`);
  }

  deposer(formData: FormData): Observable<Projet> {
    return this.http.post<Projet>(`${environment.apiUrl}/projets`, formData);
  }

  pdfUrl(id: number): string {
    return `${environment.apiUrl}/projets/${id}/pdf`;
  }
}
TS

# Ajout des styles des cartes à image d'arrière-plan
cat << 'CSS' >> frontend/src/styles.css

/* Cartes Catalogue avec image d'arrière-plan */
.project-bg-card {
  position: relative;
  min-height: 340px;
  background-size: cover;
  background-position: center;
  border: none;
  border-radius: var(--fr-radius);
  color: #ffffff;
  overflow: hidden;
  box-shadow: 0 8px 24px rgba(15, 23, 42, 0.16);
  transition: transform 0.2s ease, box-shadow 0.2s ease;
}
.project-bg-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 16px 36px rgba(15, 23, 42, 0.25);
}
.project-bg-card .bg-glass {
  background: rgba(15, 23, 42, 0.52);
  backdrop-filter: blur(6px);
  -webkit-backdrop-filter: blur(6px);
  border: 1px solid rgba(255, 255, 255, 0.18);
}
.project-bg-card h2, .project-bg-card h3 {
  color: #ffffff;
}
.project-bg-card .text-card-muted {
  color: rgba(255, 255, 255, 0.82);
}
.fr-badge-standard { background: #dcfce7; color: #166534; }
.fr-badge-intermediaire { background: #fef3c7; color: #92400e; }
.fr-badge-avance { background: #fee2e2; color: #991b1b; }
CSS

cat << 'TS' > "$FE/features/catalogue/catalogue.component.ts"
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { ProjetService } from '../../core/services/projet.service';
import { Projet } from '../../core/models/projet.model';
import { FileSizePipe } from '../../shared/pipes/file-size.pipe';
import { WhatsappUtil } from '../../shared/utils/whatsapp.util';

@Component({
  selector: 'app-catalogue',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink, FileSizePipe],
  template: `
    <div class="page-wrap">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
        <div>
          <h1 class="h4 fr-section-title mb-0">Catalogue des projets</h1>
          <p class="small text-secondary mb-0">
            Projets PFE, PFA, recherche et sujets tutorés EPO classés par niveau de complexité
          </p>
        </div>
        <a routerLink="/depot" class="btn btn-primary btn-sm">
          <i class="bi bi-plus-lg me-1"></i>Déposer un projet
        </a>
      </div>

      <!-- Filtres de complexité rapides -->
      <div class="d-flex flex-wrap align-items-center gap-2 mb-3">
        <span class="small text-secondary fw-semibold me-1">Niveau de complexité :</span>
        <button type="button" class="btn btn-sm"
                [class.btn-primary]="!filtres.niveauComplexite"
                [class.btn-outline-secondary]="filtres.niveauComplexite"
                (click)="filtrerNiveau('')">
          Tous
        </button>
        <button type="button" class="btn btn-sm"
                [class.btn-primary]="filtres.niveauComplexite === 'STANDARD'"
                [class.btn-outline-secondary]="filtres.niveauComplexite !== 'STANDARD'"
                (click)="filtrerNiveau('STANDARD')">
          <i class="bi bi-circle-fill text-success me-1" style="font-size:0.55rem;"></i>Standard
        </button>
        <button type="button" class="btn btn-sm"
                [class.btn-primary]="filtres.niveauComplexite === 'INTERMEDIAIRE'"
                [class.btn-outline-secondary]="filtres.niveauComplexite !== 'INTERMEDIAIRE'"
                (click)="filtrerNiveau('INTERMEDIAIRE')">
          <i class="bi bi-circle-fill text-warning me-1" style="font-size:0.55rem;"></i>Intermédiaire
        </button>
        <button type="button" class="btn btn-sm"
                [class.btn-primary]="filtres.niveauComplexite === 'AVANCE'"
                [class.btn-outline-secondary]="filtres.niveauComplexite !== 'AVANCE'"
                (click)="filtrerNiveau('AVANCE')">
          <i class="bi bi-circle-fill text-danger me-1" style="font-size:0.55rem;"></i>Avancé
        </button>
      </div>

      <!-- Barre de filtres détaillés -->
      <div class="fr-card p-3 p-md-4 mb-4">
        <form (ngSubmit)="rechercher()" class="row g-2 align-items-end">
          <div class="col-12 col-lg-3">
            <label class="form-label">Mot-clé</label>
            <div class="input-group">
              <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
              <input class="form-control" name="q" [(ngModel)]="filtres.q" placeholder="Titre, EPO, Ansible, DNS..." />
            </div>
          </div>
          <div class="col-6 col-lg-2">
            <label class="form-label">Complexité</label>
            <select class="form-select" name="niveauComplexite" [(ngModel)]="filtres.niveauComplexite">
              <option value="">Tous niveaux</option>
              <option value="STANDARD">Standard (8 Go)</option>
              <option value="INTERMEDIAIRE">Intermédiaire</option>
              <option value="AVANCE">Avancé (16 Go)</option>
            </select>
          </div>
          <div class="col-6 col-lg-2">
            <label class="form-label">Type</label>
            <select class="form-select" name="type" [(ngModel)]="filtres.type">
              <option value="">Tous</option>
              <option value="PFE">PFE</option>
              <option value="PFA">PFA</option>
              <option value="RECHERCHE">Recherche</option>
            </select>
          </div>
          <div class="col-6 col-lg-2">
            <label class="form-label">Domaine</label>
            <input class="form-control" name="domaine" [(ngModel)]="filtres.domaine" placeholder="Réseaux & Systèmes" />
          </div>
          <div class="col-6 col-lg-1">
            <label class="form-label">Année</label>
            <input type="number" class="form-control" name="annee" [(ngModel)]="filtres.annee" placeholder="2026" />
          </div>
          <div class="col-12 col-lg-2 d-flex gap-2">
            <button class="btn btn-primary flex-grow-1" type="submit">Filtrer</button>
            <button class="btn btn-outline-secondary" type="button" title="Réinitialiser" (click)="reinitialiser()">
              <i class="bi bi-arrow-counterclockwise"></i>
            </button>
          </div>
        </form>
      </div>

      <div *ngIf="loading" class="alert alert-light border text-center">Chargement...</div>
      <div *ngIf="error" class="alert alert-danger">{{ error }}</div>

      <div *ngIf="!loading && !error && projets.length === 0" class="fr-card p-5 text-center text-secondary">
        <i class="bi bi-inbox fs-1 d-block mb-2"></i>
        Aucun projet ne correspond à votre recherche.
      </div>

      <!-- Grille de cartes avec image d'arrière-plan -->
      <div class="row g-4">
        <div class="col-12 col-md-6 col-lg-4" *ngFor="let p of projets">
          <article class="project-bg-card p-3 p-md-4 h-100 d-flex flex-column"
                   [style.background-image]="cardBackground(p)">

            <div class="d-flex justify-content-between align-items-start gap-2 mb-2">
              <div class="d-flex flex-wrap gap-1">
                <span class="fr-badge fr-badge-primary">{{ p.type }}</span>
                <span class="fr-badge" [ngClass]="complexityBadgeClass(p.niveauComplexite)">
                  <i class="bi bi-bar-chart-fill me-1"></i>{{ complexityLabel(p.niveauComplexite) }}
                </span>
              </div>
              <span class="fr-badge bg-glass text-white" *ngIf="p.annee">{{ p.annee }}</span>
            </div>

            <h2 class="h6 fw-bold mb-2" style="line-height:1.35;">{{ p.titre }}</h2>

            <div class="small text-card-muted mb-2">
              <i class="bi bi-person me-1"></i>{{ p.auteurNom }}
              <span *ngIf="p.encadrant"> · <i class="bi bi-mortarboard me-1"></i>{{ p.encadrant }}</span>
            </div>

            <p class="small text-card-muted text-clamp-4 mb-3">{{ p.resume || 'Description non renseignée.' }}</p>

            <div class="mt-auto pt-2 d-flex flex-wrap align-items-center gap-2">
              <a [routerLink]="['/projets', p.id]" class="btn btn-sm btn-light fw-semibold">
                <i class="bi bi-eye me-1"></i>Voir la fiche
              </a>
              <a *ngIf="p.pdfDisponible && p.pdfUrl" [href]="pdfUrl(p.id)" target="_blank" rel="noopener"
                 class="btn btn-sm btn-outline-light">
                <i class="bi bi-file-earmark-pdf me-1"></i>PDF
              </a>
              <button type="button" class="btn btn-sm btn-success ms-auto" (click)="partager(p)" title="Partager sur WhatsApp">
                <i class="bi bi-whatsapp"></i>
              </button>
            </div>
          </article>
        </div>
      </div>

      <div class="d-flex justify-content-between align-items-center mt-4" *ngIf="totalPages > 1">
        <button class="btn btn-sm btn-outline-secondary" [disabled]="page === 0" (click)="changerPage(page - 1)">
          <i class="bi bi-chevron-left"></i> Précédent
        </button>
        <span class="small text-secondary">Page {{ page + 1 }} sur {{ totalPages }}</span>
        <button class="btn btn-sm btn-outline-secondary" [disabled]="page + 1 >= totalPages" (click)="changerPage(page + 1)">
          Suivant <i class="bi bi-chevron-right"></i>
        </button>
      </div>
    </div>
  `
})
export class CatalogueComponent implements OnInit {
  projets: Projet[] = [];
  loading = true;
  error = '';
  page = 0;
  size = 12;
  totalPages = 0;
  filtres = {
    q: '',
    type: '',
    domaine: '',
    annee: null as number | null,
    ville: '',
    niveauComplexite: ''
  };

  constructor(private projetService: ProjetService, private route: ActivatedRoute) {}

  ngOnInit(): void {
    this.route.queryParamMap.subscribe(params => {
      const q = params.get('q');
      if (q) this.filtres.q = q;
      this.charger();
    });
  }

  filtrerNiveau(niveau: string): void {
    this.filtres.niveauComplexite = niveau;
    this.page = 0;
    this.charger();
  }

  rechercher(): void { this.page = 0; this.charger(); }

  reinitialiser(): void {
    this.filtres = { q: '', type: '', domaine: '', annee: null, ville: '', niveauComplexite: '' };
    this.page = 0;
    this.charger();
  }

  changerPage(p: number): void { this.page = p; this.charger(); }

  charger(): void {
    this.loading = true;
    this.error = '';
    this.projetService.listerPublies({
      page: this.page,
      size: this.size,
      q: this.filtres.q || undefined,
      type: this.filtres.type || undefined,
      domaine: this.filtres.domaine || undefined,
      annee: this.filtres.annee,
      ville: this.filtres.ville || undefined,
      niveauComplexite: this.filtres.niveauComplexite || undefined
    }).subscribe({
      next: (res) => {
        this.projets = res.content;
        this.totalPages = res.totalPages;
        this.loading = false;
      },
      error: (err) => {
        this.error = err.message || 'Erreur chargement catalogue';
        this.loading = false;
      }
    });
  }

  cardBackground(p: Projet): string {
    const img = p.imageCouverture || '/assets/projets/default.svg';
    return `linear-gradient(180deg, rgba(8,38,39,0.28) 0%, rgba(8,38,39,0.88) 72%), url('${img}')`;
  }

  complexityLabel(niveau?: string | null): string {
    switch ((niveau || '').toUpperCase()) {
      case 'STANDARD': return 'Standard · 8 Go';
      case 'AVANCE': return 'Avancé · 16 Go';
      default: return 'Intermédiaire';
    }
  }

  complexityBadgeClass(niveau?: string | null): string {
    switch ((niveau || '').toUpperCase()) {
      case 'STANDARD': return 'fr-badge-standard';
      case 'AVANCE': return 'fr-badge-avance';
      default: return 'fr-badge-intermediaire';
    }
  }

  pdfUrl(id: number): string { return this.projetService.pdfUrl(id); }

  partager(p: Projet): void {
    const url = `${window.location.origin}/projets/${p.id}`;
    WhatsappUtil.share(`Projet FasoRelais (${p.type} · ${this.complexityLabel(p.niveauComplexite)}) : ${p.titre}`, url);
  }
}
TS

echo "==> 6. Application Flyway V3 (validation Hibernate + seed EPO)"
(cd backend && mvn -q -DskipTests package)
java -jar backend/target/api-0.0.1-SNAPSHOT.jar --spring.main.web-application-type=none

echo ""
echo "==> 7. Vérification PostgreSQL (projets EPO par complexité)"
PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db -P pager=off \
  -c "SELECT niveau_complexite, COUNT(*) AS total FROM projet WHERE auteur_nom = 'École Polytechnique de Ouagadougou (EPO)' GROUP BY niveau_complexite ORDER BY niveau_complexite;"

echo ""
echo "==> 8. Build Angular de vérification"
(cd frontend && npm run build)

echo ""
echo "=================================================================="
echo "SUCCÈS : Catalogue EPO classé par complexité + images de fond OK"
echo "Relance le backend et le frontend, puis ouvre http://localhost:4200/catalogue"
echo "=================================================================="
