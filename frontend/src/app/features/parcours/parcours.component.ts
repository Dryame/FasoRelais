import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';

interface ParcoursSpecialty {
  id: string;
  name: string;
  niveau: string;
  description: string;
  certifications: string[];
  sitesFormation: { nom: string; url: string }[];
  ressources: string[];
}

interface ParcoursTrack {
  id: string;
  title: string;
  icon: string;
  tagline: string;
  domains: string[];
  specialties: ParcoursSpecialty[];
}

@Component({
  selector: 'app-parcours',
  standalone: true,
  imports: [CommonModule, RouterLink],
  template: `
    <div class="page-wrap">
      <div class="clean-header">
        <div>
          <span class="fr-badge fr-badge-primary mb-1">Parcours &amp; Architecture circulaire</span>
          <h1>Spécialités <span class="hl">Cybersécurité, Mobile, Web &amp; Réseaux</span></h1>
          <p>Sélectionnez un pôle ou une spécialité : le détail s’affiche dans la fenêtre latérale avec les certifications reconnues, les sites de formation et les ressources.</p>
        </div>
        <a routerLink="/catalogue" class="btn btn-orange rounded-pill px-4">Catalogue PFE</a>
      </div>

      <div class="parcours-layout">
        <!-- COLONNE GAUCHE : DIAGRAMME 1 + DIAGRAMME 4 -->
        <div>
          <!-- DIAGRAMME 1 : demi-cercle + arc pointillé + capsules -->
          <section class="orbit-capsule-panel mb-4">
            <div class="section-bar-title mb-3">Les 4 pôles souverains</div>
            <div class="orbit-capsule-grid">
              <div class="orbit-half-ring"></div>
              <div class="capsule-stack">
                <div class="capsule-item" *ngFor="let t of tracks"
                     [class.active]="activeTrack.id === t.id"
                     (click)="selectTrack(t)">
                  <span class="capsule-dot"><i class="bi {{ t.icon }}"></i></span>
                  <div>
                    <div class="capsule-title">{{ t.title }}</div>
                    <div class="small text-secondary" style="font-size:0.74rem;">{{ t.tagline }}</div>
                  </div>
                </div>
              </div>
            </div>
          </section>

          <!-- DIAGRAMME 4 : Réseau radial avec courbes SVG -->
          <section class="radial-network-panel">
            <div class="d-flex flex-wrap justify-content-between align-items-center mb-2">
              <div>
                <span class="fr-badge fr-badge-primary mb-1">Réseau radial de spécialités</span>
                <h2 class="h5 fw-bold text-white mb-0">{{ activeTrack.title }}</h2>
              </div>
              <span class="small text-secondary">{{ activeTrack.specialties.length }} spécialités</span>
            </div>

            <div class="radial-svg-wrap">
              <!-- Courbes SVG -->
              <svg class="radial-svg-lines" viewBox="0 0 760 440" preserveAspectRatio="none">
                <path d="M 75 50 C 220 50, 230 220, 390 220" fill="none" stroke="#38bdf8" stroke-width="2" opacity="0.7"/>
                <path d="M 75 130 C 230 130, 230 220, 390 220" fill="none" stroke="#38bdf8" stroke-width="2" opacity="0.7"/>
                <path d="M 75 310 C 230 310, 230 220, 390 220" fill="none" stroke="#38bdf8" stroke-width="2" opacity="0.7"/>
                <path d="M 75 390 C 220 390, 230 220, 390 220" fill="none" stroke="#38bdf8" stroke-width="2" opacity="0.7"/>
                <path d="M 430 220 C 520 220, 520 55, 665 55" fill="none" stroke="#38bdf8" stroke-width="2" opacity="0.7"/>
                <path d="M 430 220 C 520 220, 520 150, 665 150" fill="none" stroke="#38bdf8" stroke-width="2" opacity="0.7"/>
                <path d="M 430 220 C 520 220, 520 290, 665 290" fill="none" stroke="#38bdf8" stroke-width="2" opacity="0.7"/>
                <path d="M 430 220 C 520 220, 520 380, 665 380" fill="none" stroke="#38bdf8" stroke-width="2" opacity="0.7"/>
              </svg>

              <!-- Nœuds gauche -->
              <div class="radial-col-left">
                <div class="radial-node-circle active" title="Cybersécurité"><i class="bi bi-shield-lock-fill"></i></div>
                <div class="radial-node-circle" title="Mobile"><i class="bi bi-phone-fill"></i></div>
                <div class="radial-node-circle" title="Web"><i class="bi bi-code-slash"></i></div>
                <div class="radial-node-circle" title="Réseaux"><i class="bi bi-hdd-network-fill"></i></div>
              </div>

              <!-- Hub central -->
              <div class="radial-col-center">
                <div class="radial-hub">
                  <i class="bi bi-diagram-3-fill d-block mb-1" style="color:var(--fr-orange);font-size:1.4rem;"></i>
                  {{ activeTrack.title }}
                </div>
              </div>

              <!-- Nœuds droite (spécialités cliquables) -->
              <div class="radial-col-right d-grid gap-2">
                <div class="radial-right-item"
                     *ngFor="let s of activeTrack.specialties"
                     [class.active]="activeSpecialty.id === s.id"
                     (click)="selectSpecialty(s)">
                  <span class="radial-right-icon"><i class="bi bi-patch-check-fill"></i></span>
                  <div class="small fw-semibold text-white" style="line-height:1.2;">{{ s.name }}</div>
                </div>
              </div>
            </div>
          </section>
        </div>

        <!-- FENÊTRE RÉDUITE LATÉRALE : DÉTAIL SPÉCIALITÉ -->
        <aside class="side-detail-panel">
          <div class="d-flex justify-content-between align-items-start mb-2">
            <div>
              <span class="fr-badge fr-badge-primary mb-1">{{ activeTrack.title }}</span>
              <h2 class="h6 fw-bold mb-1">{{ activeSpecialty.name }}</h2>
              <div class="small text-secondary">Niveau : {{ activeSpecialty.niveau }}</div>
            </div>
          </div>

          <p class="small text-secondary mb-3">{{ activeSpecialty.description }}</p>

          <div class="fr-meta-box mb-3">
            <div class="fw-bold small text-uppercase mb-2" style="color:var(--fr-orange);">Certifications reconnues</div>
            <ul class="small mb-0 ps-3 d-grid gap-1 text-dark">
              <li *ngFor="let c of activeSpecialty.certifications">{{ c }}</li>
            </ul>
          </div>

          <div class="fr-meta-box mb-3">
            <div class="fw-bold small text-uppercase mb-2" style="color:var(--fr-orange);">Sites de formation de référence</div>
            <div class="d-grid gap-2">
              <a *ngFor="let site of activeSpecialty.sitesFormation"
                 [href]="site.url" target="_blank" rel="noopener"
                 class="small text-decoration-none d-flex justify-content-between align-items-center text-dark">
                <span><i class="bi bi-box-arrow-up-right me-1" style="color:var(--fr-orange);"></i>{{ site.nom }}</span>
                <span class="text-secondary" style="font-size:0.72rem;">Ouvrir</span>
              </a>
            </div>
          </div>

          <div class="fr-meta-box">
            <div class="fw-bold small text-uppercase mb-2" style="color:var(--fr-orange);">Ressources recommandées</div>
            <ul class="small mb-0 ps-3 d-grid gap-1 text-secondary">
              <li *ngFor="let r of activeSpecialty.ressources">{{ r }}</li>
            </ul>
          </div>
        </aside>
      </div>
    </div>
  `
})
export class ParcoursComponent implements OnInit {
  tracks: ParcoursTrack[] = [
    {
      id: 'cyber',
      title: 'Cybersécurité',
      icon: 'bi-shield-lock-fill',
      tagline: 'Red Team, SOC, DFIR, GRC',
      domains: ['Red Team', 'Blue Team / SOC', 'Forensique', 'Cloud Sec', 'Blockchain', 'GRC'],
      specialties: [
        {
          id: 'red-team',
          name: 'Sécurité Offensive (Red Team / Pentest)',
          niveau: 'Intermédiaire à Avancé',
          description: 'Tests d’intrusion Web, API, réseau, Active Directory, mobile, Cloud/Kubernetes et ingénierie sociale dans un cadre légal et éthique.',
          certifications: ['OSCP (Offensive Security)', 'CEH (Certified Ethical Hacker)', 'eJPT', 'CompTIA PenTest+', 'Burp Suite Certified Practitioner'],
          sitesFormation: [
            { nom: 'TryHackMe', url: 'https://tryhackme.com' },
            { nom: 'Hack The Box Academy', url: 'https://academy.hackthebox.com' },
            { nom: 'PortSwigger Web Security Academy', url: 'https://portswigger.net/web-security' },
            { nom: 'Root-Me', url: 'https://www.root-me.org' }
          ],
          ressources: ['OWASP Top 10 & ASVS', 'MITRE ATT&CK', 'Kali Linux / Parrot OS', 'Lab GNS3 / Proxmox isolé']
        },
        {
          id: 'blue-team',
          name: 'Sécurité Défensive & SOC (Blue Team)',
          niveau: 'Intermédiaire',
          description: 'Supervision SIEM, détection d’intrusion, Threat Hunting, durcissement CIS/ANSSI et réponse aux incidents.',
          certifications: ['CompTIA Security+', 'Blue Team Level 1 (BTL1)', 'GCIA / GCIH (GIAC)', 'Microsoft SC-200', 'Fortinet FCP'],
          sitesFormation: [
            { nom: 'LetsDefend', url: 'https://letsdefend.io' },
            { nom: 'Cisco NetAcad (CyberOps)', url: 'https://www.netacad.com' },
            { nom: 'Fortinet Training Institute', url: 'https://training.fortinet.com' },
            { nom: 'Wazuh Documentation', url: 'https://documentation.wazuh.com' }
          ],
          ressources: ['Sigma Rules', 'YARA', 'Wazuh / Elastic Stack', 'Suricata & Zeek']
        },
        {
          id: 'dfir',
          name: 'Forensique & Réponse à Incident (DFIR)',
          niveau: 'Avancé',
          description: 'Investigation numérique, analyse mémoire/disque, chaîne de custody et plans de reprise après cyberattaque.',
          certifications: ['GCFA', 'CHFI (EC-Council)', 'eCDFP', 'CompTIA CySA+'],
          sitesFormation: [
            { nom: 'CyberDefenders', url: 'https://cyberdefenders.org' },
            { nom: 'SANS Cyber Aces', url: 'https://www.sans.org/cyberaces/' },
            { nom: 'Volatility Labs', url: 'https://github.com/volatilityfoundation' }
          ],
          ressources: ['Autopsy', 'Volatility 3', 'Velociraptor', 'TheHive & Cortex']
        },
        {
          id: 'grc-cloud',
          name: 'Cloud Security, DevSecOps & GRC',
          niveau: 'Intermédiaire à Avancé',
          description: 'Sécurisation CI/CD, Kubernetes, Zero Trust, audits ISO 27001 et conformité données personnelles (CIL Burkina Faso).',
          certifications: ['ISO/IEC 27001 Lead Implementer', 'AWS Certified Security - Specialty', 'CKS', 'EBIOS Risk Manager'],
          sitesFormation: [
            { nom: 'AWS Skill Builder', url: 'https://skillbuilder.aws' },
            { nom: 'KodeKloud', url: 'https://kodekloud.com' },
            { nom: 'PECB', url: 'https://pecb.com' }
          ],
          ressources: ['CIS Benchmarks', 'Guides ANSSI', 'OWASP DevSecOps Guideline', 'Loi n°001-2021 CIL Burkina Faso']
        }
      ]
    },
    {
      id: 'mobile',
      title: 'Développement Mobile',
      icon: 'bi-phone-fill',
      tagline: 'Flutter, Android, iOS, Offline-first',
      domains: ['Multiplateforme', 'Natif Android', 'Natif iOS', 'Sécurité Mobile', 'Backend Mobile'],
      specialties: [
        {
          id: 'flutter',
          name: 'Développement Mobile Multiplateforme (Flutter / KMP)',
          niveau: 'Standard à Intermédiaire',
          description: 'Applications Android/iOS performantes avec mode hors-ligne, synchronisation différée et faible empreinte mémoire.',
          certifications: ['Google Associate Android Developer', 'Flutter Certified Application Developer', 'Meta React Native Professional Certificate'],
          sitesFormation: [
            { nom: 'Google Developers Training', url: 'https://developers.google.com/learn' },
            { nom: 'Flutter Documentation', url: 'https://docs.flutter.dev' },
            { nom: 'OpenClassrooms', url: 'https://openclassrooms.com' }
          ],
          ressources: ['Dart & Flutter SDK', 'Riverpod / Bloc', 'SQLite / Drift / Hive', 'WorkManager']
        },
        {
          id: 'mobile-sec',
          name: 'Sécurité & Publication Mobile (OWASP MASVS)',
          niveau: 'Intermédiaire',
          description: 'Stockage sécurisé, interception TLS contrôlée, protection contre le reverse engineering et publication Play Store / App Store.',
          certifications: ['OWASP MASVS', 'Android Security Essentials', 'eWPTX Mobile'],
          sitesFormation: [
            { nom: 'OWASP Mobile Security', url: 'https://owasp.org/www-project-mobile-security/' },
            { nom: 'Android Developers Security', url: 'https://developer.android.com/privacy-and-security' }
          ],
          ressources: ['MobSF', 'Frida', 'Android Keystore', 'ProGuard / R8']
        }
      ]
    },
    {
      id: 'web',
      title: 'Développement Web',
      icon: 'bi-code-slash',
      tagline: 'Frontend, Backend, API REST, Fullstack',
      domains: ['Frontend', 'Backend', 'Fullstack', 'Qualité & Sécurité Web'],
      specialties: [
        {
          id: 'frontend',
          name: 'Frontend Moderne (Angular / React / TypeScript)',
          niveau: 'Standard à Intermédiaire',
          description: 'Interfaces réactives, mobile-first, accessibles et optimisées pour les connexions lentes.',
          certifications: ['Meta Front-End Developer', 'Angular Developer Certification', 'JavaScript Algorithms & Data Structures'],
          sitesFormation: [
            { nom: 'Angular.dev', url: 'https://angular.dev' },
            { nom: 'MDN Web Docs', url: 'https://developer.mozilla.org' },
            { nom: 'Frontend Mentor', url: 'https://www.frontendmentor.io' }
          ],
          ressources: ['TypeScript Handbook', 'Web.dev Performance', 'Bootstrap / Tailwind', 'WCAG Accessibility']
        },
        {
          id: 'backend-web',
          name: 'Backend & API Souveraines (Spring Boot / Node / PostgreSQL)',
          niveau: 'Intermédiaire à Avancé',
          description: 'API REST sécurisées, authentification JWT, gestion des rôles, validation serveur et stockage documentaire contrôlé.',
          certifications: ['Spring Certified Professional', 'AWS Certified Developer - Associate', 'PostgreSQL Associate (EDB)'],
          sitesFormation: [
            { nom: 'Spring Academy', url: 'https://spring.academy' },
            { nom: 'PostgreSQL Documentation', url: 'https://www.postgresql.org/docs/' },
            { nom: 'Roadmap.sh Backend', url: 'https://roadmap.sh/backend' }
          ],
          ressources: ['Spring Boot Docs', 'OWASP API Security Top 10', 'Postman Learning Center', 'Flyway Migrations']
        }
      ]
    },
    {
      id: 'reseau',
      title: 'Administration Réseaux & Systèmes',
      icon: 'bi-hdd-network-fill',
      tagline: 'Linux, Cisco, Virtualisation, Supervision',
      domains: ['SysAdmin', 'Réseaux IP', 'Virtualisation', 'Supervision', 'NetDevOps'],
      specialties: [
        {
          id: 'sysadmin',
          name: 'Administration Linux & Windows Server',
          niveau: 'Standard à Intermédiaire',
          description: 'Gestion des comptes, annuaire, DNS/DHCP/NTP, durcissement CIS/ANSSI, sauvegarde 3-2-1 et PRA.',
          certifications: ['LPIC-1 / LPIC-2', 'CompTIA Linux+', 'Microsoft AZ-800 / AZ-801', 'Red Hat RHCSA'],
          sitesFormation: [
            { nom: 'Linux Foundation Training', url: 'https://training.linuxfoundation.org' },
            { nom: 'Cisco NetAcad', url: 'https://www.netacad.com' },
            { nom: 'Microsoft Learn', url: 'https://learn.microsoft.com' }
          ],
          ressources: ['Debian / Ubuntu Server Docs', 'Ansible Documentation', 'Proxmox VE Admin Guide', 'Lynis / OpenSCAP']
        },
        {
          id: 'reseau-ip',
          name: 'Réseaux d’entreprise, VPN & Segmentation',
          niveau: 'Intermédiaire',
          description: 'VLAN, routage inter-VLAN, DMZ, pare-feu pfSense/OPNsense, tunnels WireGuard/IPsec et haute disponibilité.',
          certifications: ['Cisco CCNA (200-301)', 'CompTIA Network+', 'Fortinet FCA / FCP', 'pfSense Certified'],
          sitesFormation: [
            { nom: 'Cisco NetAcad CCNA', url: 'https://www.netacad.com' },
            { nom: 'GNS3 Academy', url: 'https://www.gns3.com' },
            { nom: 'NetworkLessons', url: 'https://networklessons.com' }
          ],
          ressources: ['Wireshark', 'pfSense Docs', 'GNS3 / EVE-NG', 'WireGuard Whitepaper']
        },
        {
          id: 'netdevops',
          name: 'Automatisation & NetDevOps (Ansible, Python, Terraform)',
          niveau: 'Avancé',
          description: 'Infrastructure as Code, inventaire YAML, Netmiko, NAPALM, CI/CD réseau et validation des changements.',
          certifications: ['Red Hat Certified Specialist in Ansible Automation', 'HashiCorp Terraform Associate', 'Cisco DevNet Associate'],
          sitesFormation: [
            { nom: 'Cisco DevNet', url: 'https://developer.cisco.com' },
            { nom: 'HashiCorp Learn', url: 'https://developer.hashicorp.com/terraform/tutorials' },
            { nom: 'Ansible Galaxy', url: 'https://galaxy.ansible.com' }
          ],
          ressources: ['Ansible Docs', 'NetBox API', 'NAPALM', 'Batfish']
        }
      ]
    }
  ];

  activeTrack: ParcoursTrack = this.tracks[0];
  activeSpecialty: ParcoursSpecialty = this.tracks[0].specialties[0];

  ngOnInit(): void {}

  selectTrack(t: ParcoursTrack): void {
    this.activeTrack = t;
    this.activeSpecialty = t.specialties[0];
  }

  selectSpecialty(s: ParcoursSpecialty): void {
    this.activeSpecialty = s;
  }
}
