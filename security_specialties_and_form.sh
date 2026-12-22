#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
echo "==> 1. Génération des 6 visuels SVG sécurité"

ASSETS="frontend/src/assets/projets"
mkdir -p "$ASSETS"

make_sec_svg() {
  local file="$1" c1="$2" c2="$3" accent="$4" icon="$5"
  cat << SVG > "$ASSETS/$file"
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
  <circle cx="670" cy="110" r="160" fill="$accent" opacity="0.2"/>
  <circle cx="120" cy="420" r="180" fill="$accent" opacity="0.14"/>
  <g transform="translate(520,150) scale(2.2)" fill="none" stroke="rgba(255,255,255,0.9)" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
    $icon
  </g>
</svg>
SVG
}

ICON_SHIELD='<path d="M12 2l8 4v6c0 5-3.5 9-8 10-4.5-1-8-5-8-10V6l8-4z"/><path d="M9 12l2 2 4-4"/>'
ICON_CROSSHAIR='<circle cx="12" cy="12" r="9"/><line x1="12" y1="2" x2="12" y2="6"/><line x1="12" y1="18" x2="12" y2="22"/><line x1="2" y1="12" x2="6" y2="12"/><line x1="18" y1="12" x2="22" y2="12"/>'
ICON_RADAR='<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="5"/><circle cx="12" cy="12" r="1.5"/><line x1="12" y1="12" x2="19" y2="5"/>'
ICON_SEARCH='<circle cx="11" cy="11" r="7"/><line x1="21" y1="21" x2="16.5" y2="16.5"/>'
ICON_CLOUD='<path d="M7 18h10a4 4 0 0 0 .8-7.9A5.5 5.5 0 0 0 7 9.5 4.5 4.5 0 0 0 7 18z"/><path d="M12 11v5"/><path d="M9.5 13.5L12 11l2.5 2.5"/>'
ICON_CHAIN='<path d="M10 13a5 5 0 0 0 7.5.5l3-3a5 5 0 0 0-7-7l-1.5 1.5"/><path d="M14 11a5 5 0 0 0-7.5-.5l-3 3a5 5 0 0 0 7 7l1.5-1.5"/>'

make_sec_svg "sec-offensive.svg" "#450a0a" "#991b1b" "#fca5a5" "$ICON_CROSSHAIR"
make_sec_svg "sec-defensive.svg" "#0f172a" "#1e3a8a" "#60a5fa" "$ICON_SHIELD"
make_sec_svg "sec-forensic.svg" "#292524" "#57534e" "#fbbf24" "$ICON_SEARCH"
make_sec_svg "sec-cloud.svg" "#0c4a6e" "#0369a1" "#38bdf8" "$ICON_CLOUD"
make_sec_svg "sec-web3.svg" "#3b0764" "#6d28d9" "#c084fc" "$ICON_CHAIN"
make_sec_svg "sec-grc.svg" "#064e3b" "#047857" "#34d399" "$ICON_RADAR"

echo "==> 2. Migration Flyway V6 : colonne specialite + 33 sujets sécurité offensive/défensive"

MIG="backend/src/main/resources/db/migration/V6__security_specialties.sql"
cat << 'SQL' > "$MIG"
-- ============================================================
-- FasoRelais - Migration V6
-- Ajout specialite + intégration des spécialités Sécurité Offensive & Défensive
-- ============================================================

ALTER TABLE projet ADD COLUMN IF NOT EXISTS specialite VARCHAR(180);

-- Sécurité Offensive (Red Team)
INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Test d'intrusion d'applications Web et API REST (OWASP Top 10)$$, $$PFE$$, $$Audit offensif d'une application web et de ses API REST : reconnaissance, exploitation des vulnérabilités OWASP Top 10, post-exploitation et rapport de remédiation. | Outils : Burp Suite, OWASP ZAP, Postman, Kali Linux.$$, 2026, $$Sécurité Offensive (Red Team)$$, $$Pentest Web & API$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/sec-offensive.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Test d'intrusion d'applications Web et API REST (OWASP Top 10)$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Test d'intrusion réseau et infrastructure d'entreprise$$, $$PFE$$, $$Reconnaissance réseau, exploitation des services exposés, pivotement interne et élévation de privilèges dans un lab virtualisé. | Outils : Nmap, Metasploit, Nessus/OpenVAS, GNS3/EVE-NG.$$, 2026, $$Sécurité Offensive (Red Team)$$, $$Pentest Réseau & Infra$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/sec-offensive.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Test d'intrusion réseau et infrastructure d'entreprise$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Audit de sécurité Active Directory et mouvements latéraux (Kerberoasting, NTLM)$$, $$PFE$$, $$Cartographie d'un annuaire Active Directory, identification des mauvaises configurations, Kerberoasting, délégations et chemins d'attaque vers le contrôleur de domaine. | Outils : BloodHound, Impacket, Mimikatz (lab), Windows Server.$$, 2026, $$Sécurité Offensive (Red Team)$$, $$Active Directory Attack$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$AVANCE$$, $$/assets/projets/sec-offensive.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Audit de sécurité Active Directory et mouvements latéraux (Kerberoasting, NTLM)$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Sécurité mobile offensive : analyse et test d'intrusion Android / iOS$$, $$PFA$$, $$Décompilation, instrumentation dynamique, interception TLS et recherche de vulnérabilités dans une application mobile. | Outils : Frida, Objection, MobSF, Burp Suite, émulateur Android.$$, 2026, $$Sécurité Offensive (Red Team)$$, $$Pentest Mobile$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/sec-offensive.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Sécurité mobile offensive : analyse et test d'intrusion Android / iOS$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Campagne de sensibilisation et simulation de phishing (Ingénierie sociale)$$, $$PFA$$, $$Mise en place d'une campagne contrôlée de sensibilisation, création de scénarios réalistes et mesure du taux de clic / signalement. | Outils : GoPhish, analyse SMTP, charte d'éthique.$$, 2026, $$Sécurité Offensive (Red Team)$$, $$Ingénierie Sociale & Phishing$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$STANDARD$$, $$/assets/projets/sec-offensive.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Campagne de sensibilisation et simulation de phishing (Ingénierie sociale)$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Renseignement en sources ouvertes (OSINT) et cartographie de surface d'attaque$$, $$PFA$$, $$Collecte automatisée d'informations publiques, cartographie des domaines, sous-domaines, fuites et exposition externe d'une organisation fictive. | Outils : theHarvester, Shodan, Maltego, SpiderFoot.$$, 2026, $$Sécurité Offensive (Red Team)$$, $$OSINT & Surface d'attaque$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$STANDARD$$, $$/assets/projets/sec-offensive.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Renseignement en sources ouvertes (OSINT) et cartographie de surface d'attaque$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Sécurité offensive Cloud & Kubernetes : escalade de privilèges et mauvaises configurations$$, $$PFE$$, $$Évaluation des mauvaises configurations IAM, buckets exposés, conteneurs privilégiés et chemins d'évasion dans Kubernetes. | Outils : kube-hunter, Trivy, AWS/Azure CLI, Docker.$$, 2026, $$Sécurité Offensive (Red Team)$$, $$Pentest Cloud & K8s$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$AVANCE$$, $$/assets/projets/sec-offensive.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Sécurité offensive Cloud & Kubernetes : escalade de privilèges et mauvaises configurations$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Sécurité des objets connectés (IoT) : test firmware, matériel et radio (Wi-Fi/BLE/RFID)$$, $$PFE$$, $$Analyse de firmware, extraction de secrets, test des interfaces matérielles (UART/JTAG) et sniffing radio. | Outils : binwalk, Ghidra, HackRF/RTL-SDR, logic analyzer.$$, 2026, $$Sécurité Offensive (Red Team)$$, $$Hardware & IoT Hacking$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$AVANCE$$, $$/assets/projets/sec-offensive.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Sécurité des objets connectés (IoT) : test firmware, matériel et radio (Wi-Fi/BLE/RFID)$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Reverse engineering et analyse dynamique de malwares$$, $$PFE$$, $$Analyse statique et dynamique d'échantillons inoffensifs, extraction d'IOC et compréhension des techniques d'évasion. | Outils : Ghidra, x64dbg, Cuckoo/CAPE Sandbox, YARA.$$, 2026, $$Sécurité Offensive (Red Team)$$, $$Reverse Engineering & Malware$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$AVANCE$$, $$/assets/projets/sec-offensive.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Reverse engineering et analyse dynamique de malwares$$);

-- Sécurité Défensive & SOC (Blue Team)
INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Déploiement d'un SOC open-source : SIEM, corrélation d'événements et tableaux de bord$$, $$PFE$$, $$Collecte centralisée, création de règles de détection et tableaux de bord de supervision sécurité. | Outils : Wazuh, Elastic Stack, Suricata, MITRE ATT&CK.$$, 2026, $$Sécurité Défensive & SOC (Blue Team)$$, $$SOC & SIEM$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/sec-defensive.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Déploiement d'un SOC open-source : SIEM, corrélation d'événements et tableaux de bord$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Détection d'intrusion réseau et réponse automatisée (IDS/IPS, NDR, Wazuh)$$, $$PFE$$, $$Inspection du trafic, signature et anomalie, blocage automatisé et enrichissement des alertes. | Outils : Suricata, Zeek, Wazuh, pfSense.$$, 2026, $$Sécurité Défensive & SOC (Blue Team)$$, $$IDS/IPS & NDR$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/sec-defensive.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Détection d'intrusion réseau et réponse automatisée (IDS/IPS, NDR, Wazuh)$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Architecture Zero Trust et micro-segmentation réseau$$, $$PFE$$, $$Conception d'une architecture Zero Trust : identité forte, segmentation applicative, politiques dynamiques et supervision. | Outils : OPNsense, WireGuard, Keycloak, Proxmox.$$, 2026, $$Sécurité Défensive & SOC (Blue Team)$$, $$Zero Trust Architecture$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$AVANCE$$, $$/assets/projets/sec-defensive.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Architecture Zero Trust et micro-segmentation réseau$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Threat Hunting et renseignement sur les menaces (CTI, MITRE ATT&CK)$$, $$PFE$$, $$Collecte d'indicateurs de compromission, mapping ATT&CK et scénarios de chasse aux menaces dans les journaux. | Outils : OpenCTI, MISP, Sigma, Elastic.$$, 2026, $$Sécurité Défensive & SOC (Blue Team)$$, $$Threat Hunting & CTI$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$AVANCE$$, $$/assets/projets/sec-defensive.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Threat Hunting et renseignement sur les menaces (CTI, MITRE ATT&CK)$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Durcissement de serveurs et postes de travail selon CIS / ANSSI$$, $$PFA$$, $$Audit avant/après, application des benchmarks CIS et automatisation des remédiations. | Outils : Lynis, OpenSCAP, Ansible, Wazuh.$$, 2026, $$Sécurité Défensive & SOC (Blue Team)$$, $$Hardening & Benchmark CIS/ANSSI$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$STANDARD$$, $$/assets/projets/sec-defensive.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Durcissement de serveurs et postes de travail selon CIS / ANSSI$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Sécurité des infrastructures industrielles et systèmes OT/SCADA$$, $$PFE$$, $$Segmentation IT/OT, supervision des équipements industriels simulés et détection des anomalies. | Outils : Modbus/OPC-UA simulator, Wireshark, Wazuh, pfSense.$$, 2026, $$Sécurité Défensive & SOC (Blue Team)$$, $$Sécurité OT / SCADA$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$AVANCE$$, $$/assets/projets/sec-defensive.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Sécurité des infrastructures industrielles et systèmes OT/SCADA$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Protection DDoS, WAF et sécurisation des API en production$$, $$PFA$$, $$Mise en place d'un WAF, limitation de débit, filtrage applicatif et tests de charge contrôlés. | Outils : ModSecurity/Coraza, Nginx, HAProxy, OWASP CRS.$$, 2026, $$Sécurité Défensive & SOC (Blue Team)$$, $$WAF & Protection API$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/sec-defensive.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Protection DDoS, WAF et sécurisation des API en production$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Gestion des identités et des accès privilégiés (IAM / PAM / MFA)$$, $$PFA$$, $$Authentification centralisée, MFA, coffre-fort de secrets et traçabilité des accès à privilèges. | Outils : Keycloak, FreeIPA, Vault, TOTP/WebAuthn.$$, 2026, $$Sécurité Défensive & SOC (Blue Team)$$, $$IAM / PAM / MFA$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$STANDARD$$, $$/assets/projets/sec-defensive.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Gestion des identités et des accès privilégiés (IAM / PAM / MFA)$$);

-- Forensique & Réponse à Incident (DFIR)
INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Réponse à incident et forensique numérique (DFIR) sur environnements Windows/Linux$$, $$PFE$$, $$Scénario d'intrusion simulé, collecte de preuves, chronologie d'incident et rapport post-incident. | Outils : Velociraptor, TheHive, Cortex, Autopsy, Volatility.$$, 2026, $$Forensique & Réponse à Incident$$, $$DFIR$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$AVANCE$$, $$/assets/projets/sec-forensic.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Réponse à incident et forensique numérique (DFIR) sur environnements Windows/Linux$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Analyse post-mortem mémoire et disque après compromission$$, $$PFE$$, $$Prélèvement de mémoire vive, analyse de dumps disque et reconstruction des actions de l'attaquant. | Outils : Volatility 3, FTK Imager, Autopsy, LiME.$$, 2026, $$Forensique & Réponse à Incident$$, $$Mémoire & Disque$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$AVANCE$$, $$/assets/projets/sec-forensic.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Analyse post-mortem mémoire et disque après compromission$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Chaîne de custody et investigation numérique sur journaux centralisés$$, $$PFA$$, $$Intégrité des preuves, horodatage et traçabilité des investigations sur une plateforme de logs. | Outils : ELK/Graylog, hash SHA-256, procédures judiciaires.$$, 2026, $$Forensique & Réponse à Incident$$, $$Investigation & Preuve$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/sec-forensic.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Chaîne de custody et investigation numérique sur journaux centralisés$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Plan de continuité et reprise après cyberattaque (Ransomware / PRA cyber)$$, $$PFA$$, $$Simulation d'attaque par rançongiciel, procédure de confinement, restauration et continuité d'activité. | Outils : Proxmox Backup, Borg, exercices tabletop.$$, 2026, $$Forensique & Réponse à Incident$$, $$PRA & Résilience Cyber$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/sec-forensic.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Plan de continuité et reprise après cyberattaque (Ransomware / PRA cyber)$$);

-- Sécurité Cloud & DevSecOps
INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Sécurisation d'une chaîne CI/CD DevSecOps (SAST, DAST, SCA, secrets)$$, $$PFE$$, $$Intégration d'analyses statiques/dynamiques, gestion des secrets et blocage des pipelines non conformes. | Outils : GitHub Actions, SonarQube, Trivy, OWASP ZAP, Gitleaks.$$, 2026, $$Sécurité Cloud & DevSecOps$$, $$DevSecOps & CI/CD$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/sec-cloud.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Sécurisation d'une chaîne CI/CD DevSecOps (SAST, DAST, SCA, secrets)$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Audit et sécurisation d'une infrastructure Cloud (AWS / Azure / GCP / Proxmox)$$, $$PFE$$, $$Revue des configurations IAM, réseaux virtuels, journaux et chiffrement dans un environnement Cloud. | Outils : Prowler, ScoutSuite, Terraform, Cloud CLI.$$, 2026, $$Sécurité Cloud & DevSecOps$$, $$Cloud Security Posture$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$AVANCE$$, $$/assets/projets/sec-cloud.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Audit et sécurisation d'une infrastructure Cloud (AWS / Azure / GCP / Proxmox)$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Sécurité des conteneurs Docker et orchestration Kubernetes$$, $$PFA$$, $$Isolation, contrôle des images, politiques réseau et gestion des secrets dans K3s/Docker. | Outils : Docker, k3s, Trivy, Falco, RBAC.$$, 2026, $$Sécurité Cloud & DevSecOps$$, $$Sécurité Conteneurs & K8s$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/sec-cloud.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Sécurité des conteneurs Docker et orchestration Kubernetes$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Gestion des secrets, PKI interne et chiffrement des données au repos et en transit$$, $$PFA$$, $$Déploiement d'une autorité de certification interne, rotation des secrets et chiffrement TLS de bout en bout. | Outils : HashiCorp Vault, OpenSSL/StepCA, mTLS.$$, 2026, $$Sécurité Cloud & DevSecOps$$, $$Cryptographie & PKI / Secrets$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$STANDARD$$, $$/assets/projets/sec-cloud.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Gestion des secrets, PKI interne et chiffrement des données au repos et en transit$$);

-- Blockchain & Sécurité Web3
INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Audit de sécurité de smart contracts Ethereum / Solidity$$, $$PFE$$, $$Recherche de vulnérabilités (réentrance, dépassement, contrôle d'accès) et tests automatisés. | Outils : Foundry, Hardhat, Slither, Mythril.$$, 2026, $$Blockchain & Sécurité Web3$$, $$Audit Smart Contracts$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$AVANCE$$, $$/assets/projets/sec-web3.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Audit de sécurité de smart contracts Ethereum / Solidity$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Sécurisation des portefeuilles et signatures cryptographiques Web3$$, $$PFA$$, $$Gestion des clés privées, signature hors ligne, multi-signatures et prévention du phishing Web3. | Outils : ethers.js/viem, Gnosis Safe, HSM/KMS.$$, 2026, $$Blockchain & Sécurité Web3$$, $$Sécurité Portefeuilles Web3$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/sec-web3.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Sécurisation des portefeuilles et signatures cryptographiques Web3$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Détection des attaques DeFi (flash loans, réentrance, front-running)$$, $$PFE$$, $$Simulation d'attaques sur un protocole DeFi local et mise en place de contre-mesures. | Outils : Hardhat, Ganache, Foundry, monitoring on-chain.$$, 2026, $$Blockchain & Sécurité Web3$$, $$Sécurité DeFi$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$AVANCE$$, $$/assets/projets/sec-web3.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Détection des attaques DeFi (flash loans, réentrance, front-running)$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Architecture Zero-Knowledge Proof (ZKP) et confidentialité on-chain$$, $$PFE$$, $$Conception d'une preuve à divulgation nulle de connaissance pour l'authentification ou la vérification sans exposer la donnée. | Outils : Circom, SnarkJS, Solidity, ZoKrates.$$, 2026, $$Blockchain & Sécurité Web3$$, $$Zero-Knowledge & Privacy$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$AVANCE$$, $$/assets/projets/sec-web3.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Architecture Zero-Knowledge Proof (ZKP) et confidentialité on-chain$$);

-- GRC, Audit & Conformité
INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Mise en conformité ISO/IEC 27001 et évaluation des risques cyber$$, $$PFA$$, $$Analyse des écarts, analyse de risques (EBIOS RM), plan d'action et politique de sécurité. | Outils : EBIOS Risk Manager, ISO 27001, matrices de risques.$$, 2026, $$GRC, Audit & Conformité$$, $$ISO 27001 & Gestion des risques$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$STANDARD$$, $$/assets/projets/sec-grc.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Mise en conformité ISO/IEC 27001 et évaluation des risques cyber$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Conformité RGPD / loi burkinabè (CIL) et protection des données personnelles$$, $$PFA$$, $$Registre des traitements, analyse d'impact (AIPD), consentement et obligations auprès de la CIL Burkina Faso. | Outils : CNIL/RGPD, CIL, DPO toolkit.$$, 2026, $$GRC, Audit & Conformité$$, $$Protection des données & CIL$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$STANDARD$$, $$/assets/projets/sec-grc.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Conformité RGPD / loi burkinabè (CIL) et protection des données personnelles$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Politique de sécurité de l'information et gestion des crises cyber$$, $$PFA$$, $$Rédaction d'une PSSI, plan de communication de crise et exercices de simulation d'incident. | Outils : ISO 27001, NIST CSF, tabletop exercises.$$, 2026, $$GRC, Audit & Conformité$$, $$PSSI & Crise Cyber$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$STANDARD$$, $$/assets/projets/sec-grc.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Politique de sécurité de l'information et gestion des crises cyber$$);

INSERT INTO projet (titre, type, resume, annee, domaine, specialite, ville, statut, auteur_nom, auteur_email, auteur_telephone, encadrant, consentement_contact, date_creation, date_publication, niveau_complexite, image_couverture)
SELECT $$Audit de conformité et tests de résilience (Red / Purple / Blue Team)$$, $$PFE$$, $$Exercice coordonné de simulation d'attaque, détection et remédiation avec métriques de maturité. | Outils : Atomic Red Team, Caldera, Wazuh, rapports.$$, 2026, $$GRC, Audit & Conformité$$, $$Purple Team & Résilience$$, $$Ouagadougou$$, $$PUBLIE$$, $$Yameogo Idrissa$$, $$yamidrissa@epo.gov.bf$$, $$05818959$$, $$YaneCode Digital$$, TRUE, NOW(), NOW(), $$INTERMEDIAIRE$$, $$/assets/projets/sec-grc.svg$$
WHERE NOT EXISTS (SELECT 1 FROM projet WHERE titre = $$Audit de conformité et tests de résilience (Red / Purple / Blue Team)$$);
SQL

echo "==> 3. Mise à jour Backend (specialite + domaine + niveauComplexite + image auto)"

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

    @Column(length = 180)
    private String specialite;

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
    public String getSpecialite() { return specialite; }
    public void setSpecialite(String specialite) { this.specialite = specialite; }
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
        String specialite,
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
                p.getSpecialite(),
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

cat << 'JAVA' > "$BASE/projet/dto/ProjetDepotRequest.java"
package com.fasorelais.api.projet.dto;

import jakarta.validation.constraints.*;

public class ProjetDepotRequest {

    @NotBlank(message = "Le titre est obligatoire")
    @Size(max = 200)
    private String titre;

    @NotBlank(message = "Le type est obligatoire (PFE, PFA ou RECHERCHE)")
    @Pattern(regexp = "PFE|PFA|RECHERCHE", message = "Type invalide (PFE, PFA ou RECHERCHE)")
    private String type;

    private String resume;

    @Min(value = 2000, message = "Année invalide")
    @Max(value = 2100, message = "Année invalide")
    private Integer annee;

    @Size(max = 120)
    private String domaine;

    @Size(max = 180)
    private String specialite;

    @Size(max = 100)
    private String ville;

    @Pattern(regexp = "STANDARD|INTERMEDIAIRE|AVANCE|", message = "Niveau de complexité invalide")
    private String niveauComplexite;

    @NotBlank(message = "Le nom de l'auteur est obligatoire")
    @Size(max = 180)
    private String auteurNom;

    @Email(message = "E-mail de l'auteur invalide")
    @Size(max = 180)
    private String auteurEmail;

    @Size(max = 40)
    private String auteurTelephone;

    @Size(max = 180)
    private String encadrant;

    @AssertTrue(message = "L'accord de diffusion et de contact est obligatoire")
    private boolean consentementContact;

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
    public String getSpecialite() { return specialite; }
    public void setSpecialite(String specialite) { this.specialite = specialite; }
    public String getVille() { return ville; }
    public void setVille(String ville) { this.ville = ville; }
    public String getNiveauComplexite() { return niveauComplexite; }
    public void setNiveauComplexite(String niveauComplexite) { this.niveauComplexite = niveauComplexite; }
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
            String domaine = (request.getDomaine() != null && !request.getDomaine().isBlank())
                    ? request.getDomaine().trim() : "Général";
            String niveau = (request.getNiveauComplexite() != null && !request.getNiveauComplexite().isBlank())
                    ? request.getNiveauComplexite().trim().toUpperCase() : "INTERMEDIAIRE";
            p.setDomaine(domaine);
            p.setSpecialite(request.getSpecialite());
            p.setNiveauComplexite(niveau);
            p.setImageCouverture(resolveImage(domaine, niveau));
            p.setVille(request.getVille());
            p.setAuteurNom(request.getAuteurNom().trim());
            p.setAuteurEmail(request.getAuteurEmail());
            p.setAuteurTelephone(request.getAuteurTelephone());
            p.setEncadrant(request.getEncadrant());
            p.setConsentementContact(request.isConsentementContact());
            p.setCheminPdf(stored.filename());
            p.setTaillePdf(stored.size());
            p.setStatut(ProjetStatut.EN_ATTENTE.name());
            Projet saved = projetRepository.save(p);
            return ProjetResponse.from(saved);
        } catch (RuntimeException e) {
            fichierService.deleteQuietly(stored.filename());
            throw e;
        }
    }

    private String resolveImage(String domaine, String niveau) {
        String d = domaine.toLowerCase();
        if (d.contains("offensive") || d.contains("red team")) return "/assets/projets/sec-offensive.svg";
        if (d.contains("défensive") || d.contains("defensive") || d.contains("soc") || d.contains("blue team")) return "/assets/projets/sec-defensive.svg";
        if (d.contains("forensique") || d.contains("incident")) return "/assets/projets/sec-forensic.svg";
        if (d.contains("cloud") || d.contains("devsecops")) return "/assets/projets/sec-cloud.svg";
        if (d.contains("blockchain") || d.contains("web3")) return "/assets/projets/sec-web3.svg";
        if (d.contains("grc") || d.contains("conformité") || d.contains("conformite")) return "/assets/projets/sec-grc.svg";
        if (d.contains("data science") || d.contains("ia")) return "/assets/projets/yc-01.svg";
        if (d.contains("iot")) return "/assets/projets/yc-09.svg";
        if (d.contains("web") || d.contains("mobile")) return "/assets/projets/yc-13.svg";
        if (d.contains("réseaux") || d.contains("reseaux")) return "/assets/projets/epo-02.svg";
        return "AVANCE".equalsIgnoreCase(niveau) ? "/assets/projets/sec-offensive.svg" : "/assets/projets/default.svg";
    }

    @Transactional(readOnly = true)
    public PageResponse<ProjetResponse> listerPublies(int page, int size, String q, String type,
                                                      String domaine, Integer annee, String ville,
                                                      String niveauComplexite, String specialite) {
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
                        cb.like(cb.lower(cb.coalesce(root.get("specialite"), "")), like),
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
            if (specialite != null && !specialite.isBlank()) {
                predicates.add(cb.equal(cb.lower(cb.coalesce(root.get("specialite"), "")), specialite.trim().toLowerCase()));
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
            @RequestParam(required = false) String niveauComplexite,
            @RequestParam(required = false) String specialite) {
        return projetService.listerPublies(page, size, q, type, domaine, annee, ville, niveauComplexite, specialite);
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

echo "==> 4. Compilation backend + migration Flyway V6"
(cd backend && mvn -q -DskipTests package)
java -jar backend/target/api-0.0.1-SNAPSHOT.jar --spring.main.web-application-type=none >/dev/null

echo "==> Vérification SQL (répartition par domaine sécurité) :"
PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db -P pager=off \
  -c "SELECT domaine, COUNT(*) AS total FROM projet WHERE domaine ILIKE '%curité%' OR domaine LIKE 'Forensique%' OR domaine LIKE 'GRC%' OR domaine LIKE 'Blockchain%' GROUP BY domaine ORDER BY domaine;"

echo "==> 5. Frontend : taxonomie par domaine + spécialités sécurité"

FE="frontend/src/app"

cat << 'TS' > "$FE/core/models/taxonomy.ts"
export interface DomainTaxonomy {
  name: string;
  icon: string;
  colorBg: string;
  colorFg: string;
  specialties: string[];
}

export const DOMAIN_TAXONOMY: DomainTaxonomy[] = [
  {
    name: 'Sécurité Offensive (Red Team)',
    icon: 'bi-crosshair',
    colorBg: '#fee2e2',
    colorFg: '#b91c1c',
    specialties: [
      'Pentest Web & API',
      'Pentest Réseau & Infra',
      'Active Directory Attack',
      'Pentest Mobile',
      'Ingénierie Sociale & Phishing',
      'OSINT & Surface d’attaque',
      'Pentest Cloud & K8s',
      'Hardware & IoT Hacking',
      'Reverse Engineering & Malware'
    ]
  },
  {
    name: 'Sécurité Défensive & SOC (Blue Team)',
    icon: 'bi-shield-check',
    colorBg: '#dbeafe',
    colorFg: '#1d4ed8',
    specialties: [
      'SOC & SIEM',
      'IDS/IPS & NDR',
      'Zero Trust Architecture',
      'Threat Hunting & CTI',
      'Hardening & Benchmark CIS/ANSSI',
      'Sécurité OT / SCADA',
      'WAF & Protection API',
      'IAM / PAM / MFA'
    ]
  },
  {
    name: 'Forensique & Réponse à Incident',
    icon: 'bi-search',
    colorBg: '#fef3c7',
    colorFg: '#b45309',
    specialties: [
      'DFIR',
      'Mémoire & Disque',
      'Investigation & Preuve',
      'PRA & Résilience Cyber'
    ]
  },
  {
    name: 'Sécurité Cloud & DevSecOps',
    icon: 'bi-cloud-lock',
    colorBg: '#e0f2fe',
    colorFg: '#0369a1',
    specialties: [
      'DevSecOps & CI/CD',
      'Cloud Security Posture',
      'Sécurité Conteneurs & K8s',
      'Cryptographie & PKI / Secrets'
    ]
  },
  {
    name: 'Blockchain & Sécurité Web3',
    icon: 'bi-link-45deg',
    colorBg: '#ede9fe',
    colorFg: '#6d28d9',
    specialties: [
      'Audit Smart Contracts',
      'Sécurité Portefeuilles Web3',
      'Sécurité DeFi',
      'Zero-Knowledge & Privacy'
    ]
  },
  {
    name: 'GRC, Audit & Conformité',
    icon: 'bi-clipboard-check',
    colorBg: '#dcfce7',
    colorFg: '#15803d',
    specialties: [
      'ISO 27001 & Gestion des risques',
      'Protection des données & CIL',
      'PSSI & Crise Cyber',
      'Purple Team & Résilience'
    ]
  },
  {
    name: 'Data Science & IA',
    icon: 'bi-cpu',
    colorBg: '#e0f2fe',
    colorFg: '#0369a1',
    specialties: [
      'Cartographie & Agriculture',
      'Chatbot & Recommandation',
      'IA Médicale & Imagerie',
      'Maintenance Prédictive'
    ]
  },
  {
    name: 'IoT & Embarqué',
    icon: 'bi-router',
    colorBg: '#dcfce7',
    colorFg: '#15803d',
    specialties: [
      'Drone Agricole',
      'Robotique Éducative',
      'IoT Industriel',
      'Capteurs Environnementaux'
    ]
  },
  {
    name: 'Développement Web & Mobile',
    icon: 'bi-phone',
    colorBg: '#ede9fe',
    colorFg: '#6d28d9',
    specialties: [
      'Logistique & Temps réel',
      'Sport & Data',
      'Climat & Agriculture',
      'Éducation interactive'
    ]
  },
  {
    name: 'Réseaux & Systèmes',
    icon: 'bi-hdd-network',
    colorBg: '#e0f2fe',
    colorFg: '#0369a1',
    specialties: [
      'Annuaire & Kerberos',
      'DNS / DHCP / NTP',
      'Supervision & Monitoring',
      'Infrastructure as Code',
      'CI/CD Réseau & Tests'
    ]
  }
];
TS

cat << 'TS' > "$FE/core/models/projet.model.ts"
export interface Projet {
  id: number;
  titre: string;
  type: 'PFE' | 'PFA' | 'RECHERCHE' | string;
  resume?: string | null;
  annee?: number | null;
  domaine?: string | null;
  specialite?: string | null;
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
  specialite?: string;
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

echo "==> 6. Refonte du formulaire de dépôt (/depot) avec Domaines -> Spécialités -> Complexité"

cat << 'TS' > "$FE/features/depot/depot.component.ts"
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { ProjetService } from '../../core/services/projet.service';
import { BesoinService } from '../../core/services/besoin.service';
import { DOMAIN_TAXONOMY, DomainTaxonomy } from '../../core/models/taxonomy';

@Component({
  selector: 'app-depot',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  template: `
    <div class="page-wrap">
      <div class="mb-3">
        <h1 class="fr-section-title">Déposer sur FasoRelais</h1>
        <p class="fr-section-sub">Toute publication est vérifiée par l’administration avant mise en ligne.</p>
      </div>

      <div class="row g-3 g-lg-4">
        <div class="col-12 col-lg-8">
          <div class="fr-card p-3 p-md-4">
            <ul class="nav fr-pills gap-2 mb-3">
              <li class="nav-item">
                <button type="button" class="nav-link" [class.active]="onglet === 'projet'" (click)="onglet = 'projet'">
                  <i class="bi bi-journal-code me-1"></i>Projet étudiant (PFE / PFA)
                </button>
              </li>
              <li class="nav-item">
                <button type="button" class="nav-link" [class.active]="onglet === 'besoin'" (click)="onglet = 'besoin'">
                  <i class="bi bi-building-add me-1"></i>Besoin du terrain
                </button>
              </li>
            </ul>

            <!-- PROJET -->
            <div *ngIf="onglet === 'projet'">
              <div *ngIf="projetSuccess" class="fr-card p-4 text-center border-success">
                <i class="bi bi-check-circle-fill text-success fs-1 mb-2"></i>
                <h2 class="h5 fw-bold font-heading">Projet déposé avec succès</h2>
                <p class="small text-secondary mb-3">
                  Statut : <span class="fr-badge fr-badge-warning">{{ projetSuccess.statut }}</span>
                  — en attente de validation par l’administration.
                </p>
                <div class="d-flex justify-content-center gap-2">
                  <a routerLink="/catalogue" class="btn btn-outline-primary btn-sm">Catalogue</a>
                  <button class="btn btn-primary btn-sm" (click)="projetSuccess = null">Nouveau dépôt</button>
                </div>
              </div>

              <div *ngIf="projetError" class="alert alert-danger py-2 small">
                <i class="bi bi-exclamation-triangle me-1"></i>{{ projetError }}
              </div>

              <form *ngIf="!projetSuccess" (ngSubmit)="submitProjet()">
                <!-- 1. Domaine & spécialité -->
                <div class="d-flex align-items-center gap-2 mb-2">
                  <span class="fr-section-badge">1</span>
                  <h2 class="h6 fw-bold mb-0">Classement par domaine et spécialité</h2>
                </div>
                <div class="row g-2 mb-3">
                  <div class="col-12 col-md-6">
                    <label class="form-label">Domaine principal <span class="text-danger">*</span></label>
                    <select class="form-select" name="domaine" [(ngModel)]="projet.domaine" (ngModelChange)="onDomaineChange()" required>
                      <option value="">— Choisir un domaine —</option>
                      <option *ngFor="let d of domaines" [value]="d.name">{{ d.name }}</option>
                    </select>
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Spécialité <span class="text-danger">*</span></label>
                    <select class="form-select" name="specialite" [(ngModel)]="projet.specialite" [disabled]="specialitesDisponibles.length === 0" required>
                      <option value="">— Choisir une spécialité —</option>
                      <option *ngFor="let s of specialitesDisponibles" [value]="s">{{ s }}</option>
                    </select>
                  </div>
                </div>

                <!-- 2. Type & complexité -->
                <div class="d-flex align-items-center gap-2 mb-2">
                  <span class="fr-section-badge">2</span>
                  <h2 class="h6 fw-bold mb-0">Type et niveau de complexité</h2>
                </div>
                <div class="row g-2 mb-3">
                  <div class="col-12 col-md-4">
                    <label class="form-label">Type <span class="text-danger">*</span></label>
                    <select class="form-select" name="type" [(ngModel)]="projet.type" required>
                      <option value="PFE">PFE — Fin d’études</option>
                      <option value="PFA">PFA — Fin d’année</option>
                      <option value="RECHERCHE">Recherche</option>
                    </select>
                  </div>
                  <div class="col-6 col-md-4">
                    <label class="form-label">Année</label>
                    <input type="number" class="form-control" name="annee" [(ngModel)]="projet.annee" min="2000" max="2100" />
                  </div>
                  <div class="col-6 col-md-4">
                    <label class="form-label">Ville</label>
                    <input class="form-control" name="ville" [(ngModel)]="projet.ville" placeholder="Ouagadougou..." />
                  </div>
                </div>

                <!-- Cartes complexité -->
                <div class="row g-2 mb-3">
                  <div class="col-12 col-md-4" *ngFor="let c of complexites">
                    <div class="fr-meta-box cursor-pointer h-100"
                         [class.border-primary]="projet.niveauComplexite === c.value"
                         (click)="projet.niveauComplexite = c.value">
                      <div class="fw-bold small">{{ c.label }}</div>
                      <div class="text-secondary" style="font-size:0.76rem;">{{ c.desc }}</div>
                    </div>
                  </div>
                </div>

                <!-- 3. Informations projet -->
                <div class="d-flex align-items-center gap-2 mb-2">
                  <span class="fr-section-badge">3</span>
                  <h2 class="h6 fw-bold mb-0">Présentation du projet</h2>
                </div>
                <div class="row g-2 mb-3">
                  <div class="col-12">
                    <label class="form-label">Titre du projet <span class="text-danger">*</span></label>
                    <input class="form-control" name="titre" [(ngModel)]="projet.titre" required maxlength="200" />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Encadrant / Structure</label>
                    <input class="form-control" name="encadrant" [(ngModel)]="projet.encadrant" placeholder="Ex: YaneCode Digital, Enseignant..." />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Auteur <span class="text-danger">*</span></label>
                    <input class="form-control" name="auteurNom" [(ngModel)]="projet.auteurNom" required />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">E-mail de contact</label>
                    <input type="email" class="form-control" name="auteurEmail" [(ngModel)]="projet.auteurEmail" />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Téléphone de contact</label>
                    <input class="form-control" name="auteurTelephone" [(ngModel)]="projet.auteurTelephone" />
                  </div>
                  <div class="col-12">
                    <label class="form-label">Résumé</label>
                    <textarea class="form-control" rows="3" name="resume" [(ngModel)]="projet.resume"></textarea>
                  </div>
                </div>

                <!-- 4. PDF & consentement -->
                <div class="d-flex align-items-center gap-2 mb-2">
                  <span class="fr-section-badge">4</span>
                  <h2 class="h6 fw-bold mb-0">Document PDF et diffusion</h2>
                </div>
                <div class="fr-upload-box mb-2">
                  <i class="bi bi-file-earmark-pdf fs-3 text-primary d-block mb-1"></i>
                  <div class="fw-semibold small mb-1">Fichier PDF obligatoire (max 10 Mo)</div>
                  <input type="file" class="form-control form-control-sm mx-auto" style="max-width:340px;" accept="application/pdf,.pdf" (change)="onPdfSelected($event)" />
                  <div class="small text-success mt-1" *ngIf="pdfFile">{{ pdfFile.name }}</div>
                </div>
                <div class="fr-meta-box mb-3">
                  <div class="form-check">
                    <input class="form-check-input" type="checkbox" id="consentProjet" name="consentementContact" [(ngModel)]="projet.consentementContact" required />
                    <label class="form-check-label small" for="consentProjet">
                      J’autorise la diffusion du projet et l’affichage de mes coordonnées. <span class="text-danger">*</span>
                    </label>
                  </div>
                </div>

                <button class="btn btn-primary w-100 py-2 fw-semibold" type="submit" [disabled]="projetLoading">
                  {{ projetLoading ? 'Envoi...' : 'Soumettre le projet' }}
                </button>
              </form>
            </div>

            <!-- BESOIN -->
            <div *ngIf="onglet === 'besoin'">
              <div *ngIf="besoinSuccess" class="fr-card p-4 text-center border-success">
                <i class="bi bi-check-circle-fill text-success fs-1 mb-2"></i>
                <h2 class="h5 fw-bold font-heading">Besoin enregistré</h2>
                <p class="small text-secondary mb-2">Statut : <strong>{{ besoinSuccess.statut }}</strong></p>
                <div class="fr-meta-box d-inline-block px-3 mb-3">
                  Code de suivi : <code class="fw-bold">{{ besoinSuccess.codeSuivi }}</code>
                </div>
                <div class="d-flex justify-content-center gap-2">
                  <button class="btn btn-primary btn-sm" (click)="resetBesoin()">Nouveau besoin</button>
                  <a routerLink="/besoins" class="btn btn-outline-primary btn-sm">Voir les besoins</a>
                </div>
              </div>

              <div *ngIf="besoinError" class="alert alert-danger py-2 small">{{ besoinError }}</div>

              <form *ngIf="!besoinSuccess" (ngSubmit)="submitBesoin()">
                <div class="row g-2 mb-3">
                  <div class="col-12">
                    <label class="form-label">Titre du besoin <span class="text-danger">*</span></label>
                    <input class="form-control" name="btitre" [(ngModel)]="besoin.titre" required />
                  </div>
                  <div class="col-12">
                    <label class="form-label">Problème constaté <span class="text-danger">*</span></label>
                    <textarea class="form-control" rows="3" name="bprobleme" [(ngModel)]="besoin.probleme" required></textarea>
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Lieu</label>
                    <input class="form-control" name="blieu" [(ngModel)]="besoin.lieu" />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Contraintes</label>
                    <input class="form-control" name="bcontraintes" [(ngModel)]="besoin.contraintes" />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Structure <span class="text-danger">*</span></label>
                    <input class="form-control" name="structureNom" [(ngModel)]="besoin.structureNom" required />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Type de structure <span class="text-danger">*</span></label>
                    <input class="form-control" name="structureType" [(ngModel)]="besoin.structureType" required />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Ville structure</label>
                    <input class="form-control" name="structureVille" [(ngModel)]="besoin.structureVille" />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Contact structure</label>
                    <input class="form-control" name="structureContact" [(ngModel)]="besoin.structureContact" />
                  </div>
                </div>
                <div class="fr-meta-box mb-3">
                  <div class="form-check">
                    <input class="form-check-input" type="checkbox" id="consentBesoin" [(ngModel)]="besoin.consentementAffichageCoordonnees" />
                    <label class="form-check-label small" for="consentBesoin">Afficher publiquement les coordonnées</label>
                  </div>
                </div>
                <button class="btn btn-primary w-100 py-2 fw-semibold" type="submit" [disabled]="besoinLoading">
                  {{ besoinLoading ? 'Enregistrement...' : 'Enregistrer le besoin' }}
                </button>
              </form>
            </div>
          </div>
        </div>

        <!-- Colonne latérale -->
        <div class="col-12 col-lg-4">
          <aside class="fr-card p-3 mb-3">
            <h2 class="h6 fw-bold font-heading mb-2">Aperçu du classement</h2>
            <div class="fr-meta-box mb-2">
              <div class="small text-secondary">Domaine</div>
              <div class="fw-semibold small">{{ projet.domaine || 'Non sélectionné' }}</div>
            </div>
            <div class="fr-meta-box mb-2">
              <div class="small text-secondary">Spécialité</div>
              <div class="fw-semibold small">{{ projet.specialite || 'Non sélectionnée' }}</div>
            </div>
            <div class="fr-meta-box">
              <div class="small text-secondary">Complexité</div>
              <div class="fw-semibold small">{{ projet.niveauComplexite }}</div>
            </div>
          </aside>

          <aside class="fr-card p-3">
            <h2 class="h6 fw-bold font-heading mb-2">Règles de confiance</h2>
            <ul class="small text-secondary ps-3 mb-0 d-grid gap-1">
              <li>Validation humaine obligatoire avant publication.</li>
              <li>PDF uniquement, 10 Mo max.</li>
              <li>Auteur cité et coordonnées avec consentement.</li>
            </ul>
          </aside>
        </div>
      </div>
    </div>
  `
})
export class DepotComponent {
  onglet: 'projet' | 'besoin' = 'projet';
  domaines: DomainTaxonomy[] = DOMAIN_TAXONOMY;
  specialitesDisponibles: string[] = [];

  complexites = [
    { value: 'STANDARD', label: 'Standard', desc: '8 Go RAM · sujet ciblé' },
    { value: 'INTERMEDIAIRE', label: 'Intermédiaire', desc: 'Multi-services / scripts' },
    { value: 'AVANCE', label: 'Avancé', desc: '16 Go RAM · multi-VM / Cloud / Red-Blue' }
  ];

  projet = {
    titre: '',
    type: 'PFE',
    resume: '',
    annee: new Date().getFullYear(),
    domaine: '',
    specialite: '',
    niveauComplexite: 'INTERMEDIAIRE',
    ville: '',
    auteurNom: '',
    auteurEmail: '',
    auteurTelephone: '',
    encadrant: '',
    consentementContact: false
  };
  pdfFile: File | null = null;
  projetLoading = false;
  projetError = '';
  projetSuccess: any = null;

  besoin = {
    titre: '', probleme: '', lieu: '', contraintes: '',
    structureNom: '', structureType: '', structureVille: '',
    structureContact: '', consentementAffichageCoordonnees: false
  };
  besoinLoading = false;
  besoinError = '';
  besoinSuccess: any = null;

  constructor(private projetService: ProjetService, private besoinService: BesoinService) {}

  onDomaineChange(): void {
    const found = this.domaines.find(d => d.name === this.projet.domaine);
    this.specialitesDisponibles = found ? [...found.specialties] : [];
    this.projet.specialite = '';
  }

  onPdfSelected(event: Event): void {
    const input = event.target as HTMLInputElement;
    this.pdfFile = input.files && input.files.length ? input.files[0] : null;
  }

  submitProjet(): void {
    this.projetError = '';
    if (!this.projet.domaine) { this.projetError = 'Choisissez un domaine.'; return; }
    if (!this.projet.specialite) { this.projetError = 'Choisissez une spécialité.'; return; }
    if (!this.projet.consentementContact) { this.projetError = 'Consentement obligatoire.'; return; }
    if (!this.pdfFile) { this.projetError = 'Le PDF est obligatoire.'; return; }
    if (this.pdfFile.size > 10 * 1024 * 1024) { this.projetError = 'PDF > 10 Mo.'; return; }

    const fd = new FormData();
    fd.append('titre', this.projet.titre.trim());
    fd.append('type', this.projet.type);
    fd.append('domaine', this.projet.domaine);
    fd.append('specialite', this.projet.specialite);
    fd.append('niveauComplexite', this.projet.niveauComplexite);
    if (this.projet.resume) fd.append('resume', this.projet.resume);
    if (this.projet.annee) fd.append('annee', String(this.projet.annee));
    if (this.projet.ville) fd.append('ville', this.projet.ville);
    fd.append('auteurNom', this.projet.auteurNom.trim());
    if (this.projet.auteurEmail) fd.append('auteurEmail', this.projet.auteurEmail);
    if (this.projet.auteurTelephone) fd.append('auteurTelephone', this.projet.auteurTelephone);
    if (this.projet.encadrant) fd.append('encadrant', this.projet.encadrant);
    fd.append('consentementContact', String(this.projet.consentementContact));
    fd.append('pdf', this.pdfFile, this.pdfFile.name);

    this.projetLoading = true;
    this.projetService.deposer(fd).subscribe({
      next: (res) => { this.projetSuccess = res; this.projetLoading = false; },
      error: (err) => { this.projetError = err.message || 'Erreur dépôt'; this.projetLoading = false; }
    });
  }

  submitBesoin(): void {
    this.besoinError = '';
    this.besoinLoading = true;
    this.besoinService.deposer(this.besoin).subscribe({
      next: (res) => { this.besoinSuccess = res; this.besoinLoading = false; },
      error: (err) => { this.besoinError = err.message || 'Erreur besoin'; this.besoinLoading = false; }
    });
  }

  resetBesoin(): void {
    this.besoinSuccess = null;
    this.besoin = {
      titre: '', probleme: '', lieu: '', contraintes: '',
      structureNom: '', structureType: '', structureVille: '',
      structureContact: '', consentementAffichageCoordonnees: false
    };
  }
}
TS

echo "==> 7. Catalogue : filtre par domaine (y compris sécurité offensive/défensive) + spécialité"
cat << 'TS' > "$FE/features/catalogue/catalogue.component.ts"
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { ProjetService } from '../../core/services/projet.service';
import { Projet } from '../../core/models/projet.model';
import { DOMAIN_TAXONOMY } from '../../core/models/taxonomy';

@Component({
  selector: 'app-catalogue',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  template: `
    <div class="page-wrap">
      <div class="fr-section-header mb-3">
        <div>
          <h1 class="fr-section-title">Catalogue des projets</h1>
          <p class="fr-section-sub">6 projets par page · classés par domaine et spécialité</p>
        </div>
        <a routerLink="/depot" class="btn btn-primary btn-sm">
          <i class="bi bi-plus-lg me-1"></i>Déposer
        </a>
      </div>

      <!-- Domaines -->
      <div class="d-flex flex-wrap gap-1 mb-2">
        <button type="button" class="btn btn-sm"
                [class.btn-primary]="!filtres.domaine"
                [class.btn-outline-secondary]="filtres.domaine"
                (click)="filtrerDomaine('')">Tous</button>
        <button type="button" class="btn btn-sm"
                *ngFor="let d of domaines"
                [class.btn-primary]="filtres.domaine === d.name"
                [class.btn-outline-secondary]="filtres.domaine !== d.name"
                (click)="filtrerDomaine(d.name)">
          <i class="bi me-1" [ngClass]="d.icon"></i>{{ d.name }}
        </button>
      </div>

      <!-- Spécialités du domaine sélectionné -->
      <div class="d-flex flex-wrap gap-1 mb-3" *ngIf="specialitesDuDomaine.length > 0">
        <button type="button" class="btn btn-sm py-1"
                [class.btn-dark]="!filtres.specialite"
                [class.btn-outline-secondary]="filtres.specialite"
                (click)="filtrerSpecialite('')">Toutes spécialités</button>
        <button type="button" class="btn btn-sm py-1"
                *ngFor="let s of specialitesDuDomaine"
                [class.btn-dark]="filtres.specialite === s"
                [class.btn-outline-secondary]="filtres.specialite !== s"
                (click)="filtrerSpecialite(s)">{{ s }}</button>
      </div>

      <!-- Complexité + recherche -->
      <div class="fr-card p-2 p-md-3 mb-3">
        <form (ngSubmit)="rechercher()" class="row g-2 align-items-center">
          <div class="col-12 col-md-5">
            <div class="input-group">
              <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
              <input class="form-control" name="q" [(ngModel)]="filtres.q" placeholder="Rechercher (Red Team, SOC, ZKP, Netmiko...)" />
            </div>
          </div>
          <div class="col-6 col-md-2">
            <select class="form-select" name="niveauComplexite" [(ngModel)]="filtres.niveauComplexite">
              <option value="">Complexité</option>
              <option value="STANDARD">Standard</option>
              <option value="INTERMEDIAIRE">Intermédiaire</option>
              <option value="AVANCE">Avancé</option>
            </select>
          </div>
          <div class="col-6 col-md-2">
            <select class="form-select" name="type" [(ngModel)]="filtres.type">
              <option value="">Tous types</option>
              <option value="PFE">PFE</option>
              <option value="PFA">PFA</option>
              <option value="RECHERCHE">Recherche</option>
            </select>
          </div>
          <div class="col-12 col-md-3 d-flex gap-1">
            <button class="btn btn-primary flex-grow-1" type="submit">Filtrer</button>
            <button class="btn btn-outline-secondary" type="button" (click)="reinitialiser()">
              <i class="bi bi-arrow-counterclockwise"></i>
            </button>
          </div>
        </form>
      </div>

      <div *ngIf="loading" class="alert alert-light border text-center py-2">Chargement...</div>
      <div *ngIf="error" class="alert alert-danger py-2">{{ error }}</div>
      <div *ngIf="!loading && !error && projets.length === 0" class="fr-card p-4 text-center text-secondary small">
        Aucun projet trouvé.
      </div>

      <div class="row g-3">
        <div class="col-12 col-md-6 col-lg-4" *ngFor="let p of projets">
          <article class="project-bg-card h-100" [style.background-image]="cardBackground(p)">
            <div class="card-top-meta">
              <span class="fr-badge fr-badge-primary">{{ p.type }}</span>
              <span class="fr-badge" [ngClass]="complexityBadgeClass(p.niveauComplexite)">
                {{ complexityLabel(p.niveauComplexite) }}
              </span>
            </div>
            <h2 class="card-title-simple">{{ p.titre }}</h2>
            <p class="card-desc-simple">{{ shortDescription(p.resume) }}</p>
            <div class="card-footer-simple">
              <span class="card-sub"><i class="bi bi-layers me-1"></i>{{ p.specialite || p.domaine || p.auteurNom }}</span>
              <div class="d-flex gap-1">
                <a *ngIf="p.pdfDisponible && p.pdfUrl" [href]="pdfUrl(p.id)" target="_blank" rel="noopener"
                   class="btn btn-sm btn-light py-1 px-2"><i class="bi bi-file-earmark-pdf"></i></a>
                <a [routerLink]="['/projets', p.id]" class="btn btn-sm btn-light fw-semibold py-1 px-2">Voir</a>
              </div>
            </div>
          </article>
        </div>
      </div>

      <div class="d-flex justify-content-between align-items-center mt-3" *ngIf="totalPages > 1">
        <button class="btn btn-sm btn-outline-secondary" [disabled]="page === 0" (click)="changerPage(page - 1)">Précédent</button>
        <span class="small text-secondary">Page {{ page + 1 }} / {{ totalPages }} ({{ totalElements }})</span>
        <button class="btn btn-sm btn-outline-secondary" [disabled]="page + 1 >= totalPages" (click)="changerPage(page + 1)">Suivant</button>
      </div>
    </div>
  `
})
export class CatalogueComponent implements OnInit {
  domaines = DOMAIN_TAXONOMY;
  specialitesDuDomaine: string[] = [];
  projets: Projet[] = [];
  loading = true;
  error = '';
  page = 0;
  size = 6;
  totalPages = 0;
  totalElements = 0;

  filtres = {
    q: '',
    type: '',
    domaine: '',
    specialite: '',
    niveauComplexite: ''
  };

  constructor(private projetService: ProjetService, private route: ActivatedRoute) {}

  ngOnInit(): void {
    this.route.queryParamMap.subscribe(params => {
      this.filtres.q = params.get('q') || '';
      this.filtres.domaine = params.get('domaine') || '';
      this.filtres.specialite = '';
      this.updateSpecialites();
      this.page = 0;
      this.charger();
    });
  }

  updateSpecialites(): void {
    const d = this.domaines.find(x => x.name === this.filtres.domaine);
    this.specialitesDuDomaine = d ? [...d.specialties] : [];
  }

  filtrerDomaine(name: string): void {
    this.filtres.domaine = name;
    this.filtres.specialite = '';
    this.updateSpecialites();
    this.page = 0;
    this.charger();
  }

  filtrerSpecialite(sp: string): void {
    this.filtres.specialite = sp;
    this.page = 0;
    this.charger();
  }

  rechercher(): void { this.page = 0; this.charger(); }
  reinitialiser(): void {
    this.filtres = { q: '', type: '', domaine: '', specialite: '', niveauComplexite: '' };
    this.specialitesDuDomaine = [];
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
      specialite: this.filtres.specialite || undefined,
      niveauComplexite: this.filtres.niveauComplexite || undefined
    }).subscribe({
      next: (res) => {
        this.projets = res.content;
        this.totalPages = res.totalPages;
        this.totalElements = res.totalElements;
        this.loading = false;
      },
      error: (err) => {
        this.error = err.message || 'Erreur catalogue';
        this.loading = false;
      }
    });
  }

  shortDescription(resume?: string | null): string {
    if (!resume) return 'Projet académique validé.';
    return resume.split('|')[0].trim();
  }

  cardBackground(p: Projet): string {
    const img = p.imageCouverture || '/assets/projets/default.svg';
    return `linear-gradient(180deg, rgba(8,36,37,0.32) 0%, rgba(8,36,37,0.88) 76%), url('${img}')`;
  }

  complexityLabel(niveau?: string | null): string {
    switch ((niveau || '').toUpperCase()) {
      case 'STANDARD': return 'Standard';
      case 'AVANCE': return 'Avancé';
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
}
TS

echo "==> 8. Accueil : domaines critiques mis à jour (sécurité offensive/défensive)"
sed -i "s/name: 'Cybersécurité & Blockchain', icon: 'bi-shield-lock'/name: 'Sécurité Offensive (Red Team)', icon: 'bi-crosshair'/" "$FE/features/accueil/accueil.component.ts" || true

echo "==> 9. Build Angular"
(cd frontend && npm run build)

echo ""
echo "=================================================================="
echo "SUCCÈS : Sécurité Offensive & Défensive intégrées, classées par domaine."
echo "Formulaire /depot refondu avec Domaines -> Spécialités -> Complexité."
echo "Relance backend + frontend puis vérifie http://localhost:4200/catalogue"
echo "=================================================================="
