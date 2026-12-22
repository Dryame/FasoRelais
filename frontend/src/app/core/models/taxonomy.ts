export interface DomainTaxonomy {
  name: string;
  family: string;
  icon: string;
  colorBg: string;
  colorFg: string;
  specialties: string[];
}

export const DOMAIN_FAMILIES = [
  'Cybersécurité & Gouvernance',
  'Data, IoT & Applications',
  'Infrastructures & Systèmes'
] as const;

export const DOMAIN_TAXONOMY: DomainTaxonomy[] = [
  // --- FAMILLE 1 : CYBERSÉCURITÉ & GOUVERNANCE ---
  {
    name: 'Sécurité Offensive (Red Team)',
    family: 'Cybersécurité & Gouvernance',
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
    family: 'Cybersécurité & Gouvernance',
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
    family: 'Cybersécurité & Gouvernance',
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
    family: 'Cybersécurité & Gouvernance',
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
    family: 'Cybersécurité & Gouvernance',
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
    family: 'Cybersécurité & Gouvernance',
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

  // --- FAMILLE 2 : DATA, IOT & APPLICATIONS ---
  {
    name: 'Data Science & IA',
    family: 'Data, IoT & Applications',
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
    family: 'Data, IoT & Applications',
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
    family: 'Data, IoT & Applications',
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

  // --- FAMILLE 3 : INFRASTRUCTURES & SYSTÈMES ---
  {
    name: 'Réseaux & Systèmes',
    family: 'Infrastructures & Systèmes',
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
