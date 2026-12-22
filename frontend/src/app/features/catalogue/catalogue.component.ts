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
