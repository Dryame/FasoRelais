#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
FE="frontend/src/app"

echo "==> 1. Taxonomie structurée par familles (domaines + spécialités)"

cat << 'TS' > "$FE/core/models/taxonomy.ts"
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
TS

echo "==> 2. Styles ajoutés pour la barre latérale de filtres et puces actives"

cat << 'CSS' >> frontend/src/styles.css

/* ================= CATALOGUE : SIDEBAR FILTRES ================= */
.fr-filter-sidebar {
  position: sticky;
  top: 76px;
}

.fr-filter-group {
  border-bottom: 1px solid var(--fr-border);
  padding-bottom: 0.85rem;
  margin-bottom: 0.85rem;
}
.fr-filter-group:last-child {
  border-bottom: none;
  margin-bottom: 0;
  padding-bottom: 0;
}

.fr-filter-label {
  font-size: 0.74rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.05em;
  color: var(--fr-muted);
  margin-bottom: 0.45rem;
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.fr-specialty-list {
  display: grid;
  gap: 0.25rem;
  max-height: 230px;
  overflow-y: auto;
  padding-right: 0.2rem;
}

.fr-specialty-btn {
  display: flex;
  align-items: center;
  justify-content: space-between;
  width: 100%;
  text-align: left;
  border: 1px solid transparent;
  background: #f8fafc;
  color: #334155;
  font-size: 0.8rem;
  font-weight: 500;
  padding: 0.42rem 0.6rem;
  border-radius: 8px;
  transition: all 0.14s ease;
}
.fr-specialty-btn:hover {
  background: #f0fdfa;
  color: var(--fr-primary);
}
.fr-specialty-btn.active {
  background: var(--fr-accent-soft);
  color: var(--fr-primary);
  border-color: var(--fr-accent);
  font-weight: 600;
}

.fr-filter-chip {
  display: inline-flex;
  align-items: center;
  gap: 0.35rem;
  background: #e0f2fe;
  color: #0369a1;
  font-size: 0.76rem;
  font-weight: 600;
  padding: 0.25rem 0.6rem;
  border-radius: 999px;
}
.fr-filter-chip button {
  border: none;
  background: transparent;
  color: inherit;
  padding: 0;
  line-height: 1;
  font-size: 0.9rem;
  cursor: pointer;
}
CSS

echo "==> 3. Catalogue réorganisé (Sidebar structurée + puces + 6 projets/page)"

cat << 'TS' > "$FE/features/catalogue/catalogue.component.ts"
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { ProjetService } from '../../core/services/projet.service';
import { Projet } from '../../core/models/projet.model';
import {
  DOMAIN_TAXONOMY,
  DOMAIN_FAMILIES,
  DomainTaxonomy
} from '../../core/models/taxonomy';

@Component({
  selector: 'app-catalogue',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  template: `
    <div class="page-wrap">
      <!-- En-tête -->
      <div class="fr-section-header mb-3">
        <div>
          <h1 class="fr-section-title">Catalogue des projets</h1>
          <p class="fr-section-sub">
            Classé par domaine et spécialité · {{ totalElements }} projet(s) publié(s)
          </p>
        </div>
        <div class="d-flex gap-2">
          <button type="button" class="btn btn-sm btn-outline-secondary d-lg-none" (click)="showMobileFilters = !showMobileFilters">
            <i class="bi bi-funnel me-1"></i>Filtres
          </button>
          <a routerLink="/depot" class="btn btn-primary btn-sm">
            <i class="bi bi-plus-lg me-1"></i>Déposer
          </a>
        </div>
      </div>

      <div class="row g-3 g-lg-4">
        <!-- SIDEBAR FILTRES -->
        <div class="col-12 col-lg-3" [class.d-none]="!showMobileFilters" [class.d-lg-block]="true">
          <aside class="fr-card p-3 fr-filter-sidebar">
            <!-- Recherche -->
            <div class="fr-filter-group">
              <div class="fr-filter-label">Recherche</div>
              <div class="input-group input-group-sm">
                <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
                <input
                  class="form-control"
                  name="q"
                  [(ngModel)]="filtres.q"
                  (keyup.enter)="rechercher()"
                  placeholder="Titre, techno, auteur..."
                />
              </div>
            </div>

            <!-- Domaine classé par famille -->
            <div class="fr-filter-group">
              <div class="fr-filter-label">
                <span>Domaine & Famille</span>
                <button *ngIf="filtres.domaine" type="button" class="btn btn-link btn-sm p-0 text-decoration-none" (click)="filtrerDomaine('')">
                  Tout
                </button>
              </div>
              <select class="form-select form-select-sm" name="domaine" [(ngModel)]="filtres.domaine" (ngModelChange)="onDomaineSelect()">
                <option value="">Tous les domaines ({{ domaines.length }})</option>
                <optgroup *ngFor="let fam of families" [label]="fam">
                  <option *ngFor="let d of domainesParFamille(fam)" [value]="d.name">
                    {{ d.name }}
                  </option>
                </optgroup>
              </select>
            </div>

            <!-- Spécialités du domaine sélectionné -->
            <div class="fr-filter-group" *ngIf="filtres.domaine">
              <div class="fr-filter-label">
                <span>Spécialité ({{ specialitesDuDomaine.length }})</span>
                <button *ngIf="filtres.specialite" type="button" class="btn btn-link btn-sm p-0 text-decoration-none" (click)="filtrerSpecialite('')">
                  Toutes
                </button>
              </div>

              <div class="fr-specialty-list">
                <button
                  type="button"
                  class="fr-specialty-btn"
                  [class.active]="!filtres.specialite"
                  (click)="filtrerSpecialite('')"
                >
                  <span>Toutes les spécialités</span>
                </button>
                <button
                  type="button"
                  class="fr-specialty-btn"
                  *ngFor="let s of specialitesDuDomaine"
                  [class.active]="filtres.specialite === s"
                  (click)="filtrerSpecialite(s)"
                >
                  <span>{{ s }}</span>
                  <i class="bi bi-check2" *ngIf="filtres.specialite === s"></i>
                </button>
              </div>
            </div>

            <!-- Complexité -->
            <div class="fr-filter-group">
              <div class="fr-filter-label">Niveau de complexité</div>
              <select class="form-select form-select-sm" name="niveauComplexite" [(ngModel)]="filtres.niveauComplexite" (ngModelChange)="rechercher()">
                <option value="">Tous niveaux</option>
                <option value="STANDARD">Standard (8 Go)</option>
                <option value="INTERMEDIAIRE">Intermédiaire</option>
                <option value="AVANCE">Avancé (16 Go)</option>
              </select>
            </div>

            <!-- Type -->
            <div class="fr-filter-group">
              <div class="fr-filter-label">Type de projet</div>
              <select class="form-select form-select-sm" name="type" [(ngModel)]="filtres.type" (ngModelChange)="rechercher()">
                <option value="">Tous les types</option>
                <option value="PFE">PFE</option>
                <option value="PFA">PFA</option>
                <option value="RECHERCHE">Recherche</option>
              </select>
            </div>

            <!-- Actions -->
            <div class="d-flex gap-2 mt-3">
              <button class="btn btn-primary btn-sm flex-grow-1" type="button" (click)="rechercher()">
                Appliquer
              </button>
              <button class="btn btn-outline-secondary btn-sm" type="button" (click)="reinitialiser()" title="Réinitialiser">
                <i class="bi bi-arrow-counterclockwise"></i>
              </button>
            </div>
          </aside>
        </div>

        <!-- CONTENU PRINCIPAL -->
        <div class="col-12 col-lg-9">
          <!-- Puces des filtres actifs -->
          <div class="d-flex flex-wrap align-items-center gap-2 mb-3" *ngIf="hasActiveFilters()">
            <span class="small text-secondary">Filtres actifs :</span>
            <span class="fr-filter-chip" *ngIf="filtres.domaine">
              <i class="bi bi-diagram-3"></i> {{ filtres.domaine }}
              <button type="button" (click)="filtrerDomaine('')">&times;</button>
            </span>
            <span class="fr-filter-chip" *ngIf="filtres.specialite">
              <i class="bi bi-bookmark"></i> {{ filtres.specialite }}
              <button type="button" (click)="filtrerSpecialite('')">&times;</button>
            </span>
            <span class="fr-filter-chip" *ngIf="filtres.niveauComplexite">
              <i class="bi bi-bar-chart"></i> {{ filtres.niveauComplexite }}
              <button type="button" (click)="filtres.niveauComplexite=''; rechercher()">&times;</button>
            </span>
            <span class="fr-filter-chip" *ngIf="filtres.type">
              <i class="bi bi-journal"></i> {{ filtres.type }}
              <button type="button" (click)="filtres.type=''; rechercher()">&times;</button>
            </span>
            <span class="fr-filter-chip" *ngIf="filtres.q">
              <i class="bi bi-search"></i> {{ filtres.q }}
              <button type="button" (click)="filtres.q=''; rechercher()">&times;</button>
            </span>
          </div>

          <div *ngIf="loading" class="alert alert-light border text-center py-2">Chargement...</div>
          <div *ngIf="error" class="alert alert-danger py-2">{{ error }}</div>

          <div *ngIf="!loading && !error && projets.length === 0" class="fr-card p-4 text-center text-secondary small">
            <i class="bi bi-inbox fs-3 d-block mb-1"></i>Aucun projet trouvé pour ces critères.
          </div>

          <!-- Grille 6 projets max -->
          <div class="row g-3">
            <div class="col-12 col-md-6 col-xl-4" *ngFor="let p of projets">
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
                  <span class="card-sub">
                    <i class="bi bi-bookmark me-1"></i>{{ p.specialite || p.domaine || p.auteurNom }}
                  </span>
                  <div class="d-flex gap-1">
                    <a *ngIf="p.pdfDisponible && p.pdfUrl" [href]="pdfUrl(p.id)" target="_blank" rel="noopener"
                       class="btn btn-sm btn-light py-1 px-2" title="PDF">
                      <i class="bi bi-file-earmark-pdf"></i>
                    </a>
                    <a [routerLink]="['/projets', p.id]" class="btn btn-sm btn-light fw-semibold py-1 px-2">Voir</a>
                  </div>
                </div>
              </article>
            </div>
          </div>

          <!-- Pagination -->
          <div class="d-flex justify-content-between align-items-center mt-3" *ngIf="totalPages > 1">
            <button class="btn btn-sm btn-outline-secondary" [disabled]="page === 0" (click)="changerPage(page - 1)">
              <i class="bi bi-chevron-left me-1"></i>Précédent
            </button>
            <span class="small text-secondary">Page {{ page + 1 }} / {{ totalPages }} ({{ totalElements }} projets)</span>
            <button class="btn btn-sm btn-outline-secondary" [disabled]="page + 1 >= totalPages" (click)="changerPage(page + 1)">
              Suivant<i class="bi bi-chevron-right ms-1"></i>
            </button>
          </div>
        </div>
      </div>
    </div>
  `
})
export class CatalogueComponent implements OnInit {
  domaines: DomainTaxonomy[] = DOMAIN_TAXONOMY;
  families: readonly string[] = DOMAIN_FAMILIES;
  specialitesDuDomaine: string[] = [];

  projets: Projet[] = [];
  loading = true;
  error = '';
  showMobileFilters = false;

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
      this.syncSpecialites();
      this.page = 0;
      this.charger();
    });
  }

  domainesParFamille(famille: string): DomainTaxonomy[] {
    return this.domaines.filter(d => d.family === famille);
  }

  onDomaineSelect(): void {
    this.filtres.specialite = '';
    this.syncSpecialites();
    this.page = 0;
    this.charger();
  }

  syncSpecialites(): void {
    const found = this.domaines.find(d => d.name === this.filtres.domaine);
    this.specialitesDuDomaine = found ? [...found.specialties] : [];
  }

  filtrerDomaine(name: string): void {
    this.filtres.domaine = name;
    this.filtres.specialite = '';
    this.syncSpecialites();
    this.page = 0;
    this.charger();
  }

  filtrerSpecialite(sp: string): void {
    this.filtres.specialite = sp;
    this.page = 0;
    this.charger();
  }

  rechercher(): void {
    this.page = 0;
    this.charger();
  }

  reinitialiser(): void {
    this.filtres = { q: '', type: '', domaine: '', specialite: '', niveauComplexite: '' };
    this.specialitesDuDomaine = [];
    this.page = 0;
    this.charger();
  }

  changerPage(p: number): void {
    this.page = p;
    this.charger();
  }

  hasActiveFilters(): boolean {
    return !!(this.filtres.q || this.filtres.type || this.filtres.domaine || this.filtres.specialite || this.filtres.niveauComplexite);
  }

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
        this.error = err.message || 'Erreur chargement catalogue';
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

  pdfUrl(id: number): string {
    return this.projetService.pdfUrl(id);
  }
}
TS

echo "==> 4. Build Angular de vérification"
(cd frontend && npm run build)

echo ""
echo "=================================================================="
echo "RÉORGANISATION TERMINÉE : Domaines classés par 3 familles, sidebar"
echo "de filtres structurée, spécialités affichées uniquement pour le domaine actif."
echo "=================================================================="
