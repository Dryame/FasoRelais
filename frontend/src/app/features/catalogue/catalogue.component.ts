import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { ProjetService } from '../../core/services/projet.service';
import { Projet } from '../../core/models/projet.model';
import { WhatsappUtil } from '../../shared/utils/whatsapp.util';
import { DOMAIN_TAXONOMY, DOMAIN_FAMILIES, DomainTaxonomy } from '../../core/models/taxonomy';

@Component({
  selector: 'app-catalogue',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  template: `
    <div class="page-wrap">
      
      <div class="clean-header mb-3">
        <div>
          <span class="fr-badge fr-badge-primary mb-1">Catalogue priorisé</span>
          <h1>Projets <span class="hl">PFE, PFA &amp; Recherche</span></h1>
          <p>Ordre de priorité : PFE → PFA → Recherche. Ouvrez une fiche pour consulter le résumé complet et les métadonnées.</p>
        </div>
      </div>

      <div class="ribbon-tabs">
        <div class="ribbon-card" [class.active]="typePrioritaire === 'PFE'" (click)="setType('PFE')">
          <strong>01 · PFE — Priorité 1</strong>
          <span>Projets de fin d’études</span>
        </div>
        <div class="ribbon-card" [class.active]="typePrioritaire === 'PFA'" (click)="setType('PFA')">
          <strong>02 · PFA — Priorité 2</strong>
          <span>Projets de fin d’année</span>
        </div>
        <div class="ribbon-card" [class.active]="typePrioritaire === 'RECHERCHE'" (click)="setType('RECHERCHE')">
          <strong>03 · Recherche — Priorité 3</strong>
          <span>Travaux de recherche</span>
        </div>
      </div>

      <div class="row g-4">
        <div class="col-12 col-lg-3">
          <aside class="fr-card p-3">
            <div class="mb-3">
              <label class="form-label">Recherche</label>
              <input class="form-control form-control-sm" name="q" [(ngModel)]="filtres.q" (keyup.enter)="rechercher()" placeholder="Titre, techno, auteur..." />
            </div>
            <div class="mb-3">
              <label class="form-label">Domaine</label>
              <select class="form-select form-select-sm" name="domaine" [(ngModel)]="filtres.domaine" (ngModelChange)="onDomaineSelect()">
                <option value="">Tous les domaines</option>
                <optgroup *ngFor="let fam of families" [label]="fam">
                  <option *ngFor="let d of domainesParFamille(fam)" [value]="d.name">{{ d.name }}</option>
                </optgroup>
              </select>
            </div>
            <div class="mb-3" *ngIf="filtres.domaine">
              <label class="form-label">Spécialité</label>
              <select class="form-select form-select-sm" name="specialite" [(ngModel)]="filtres.specialite" (ngModelChange)="rechercher()">
                <option value="">Toutes les spécialités</option>
                <option *ngFor="let s of specialitesDuDomaine" [value]="s">{{ s }}</option>
              </select>
            </div>
            <div class="mb-3">
              <label class="form-label">Complexité PFE</label>
              <select class="form-select form-select-sm" name="niveauComplexite" [(ngModel)]="filtres.niveauComplexite" (ngModelChange)="rechercher()">
                <option value="">Tous niveaux</option>
                <option value="STANDARD">PFE · Standard</option>
                <option value="INTERMEDIAIRE">PFE · Intermédiaire</option>
                <option value="AVANCE">PFE · Avancé</option>
              </select>
            </div>
            <div class="d-grid gap-2">
              <button class="btn btn-orange btn-sm" (click)="rechercher()">Appliquer</button>
              <button class="btn btn-outline-secondary btn-sm" (click)="reinitialiser()">Réinitialiser</button>
            </div>
          </aside>
        </div>

        <div class="col-12 col-lg-9">
          <div *ngIf="loading" class="fr-card p-4 text-center text-secondary">Chargement du catalogue...</div>
          <div *ngIf="error" class="alert alert-danger py-2">{{ error }}</div>

          <!-- CARTES SANS DESCRIPTION -->
          <div class="cat-grid" *ngIf="!loading && !error && projets.length > 0">
            <article class="editorial-card" *ngFor="let p of projets">
              <div class="editorial-card-media" [style.background-image]="cardBackground(p)">
                <div class="d-flex justify-content-between align-items-center">
                  <span class="editorial-pfe-badge">{{ p.type }} · {{ complexityLabel(p.niveauComplexite) }}</span>
                  <span class="fr-badge fr-badge-neutral" *ngIf="p.annee">{{ p.annee }}</span>
                </div>
                <span class="fr-badge fr-badge-neutral" style="max-width:80%;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">
                  {{ p.specialite || p.domaine || 'Projet' }}
                </span>
              </div>
              <div class="editorial-card-body">
                <h2 class="editorial-card-title">{{ p.titre }}</h2>
                <div class="editorial-footer">
                  <a [routerLink]="['/projets', p.id]" class="editorial-btn-primary">Ouvrir le projet</a>
                  <button type="button" class="editorial-btn-icon" (click)="partager(p)" title="Partager sur WhatsApp">
                    <i class="bi bi-whatsapp"></i>
                  </button>
                </div>
              </div>
            </article>
          </div>

          <nav class="d-flex justify-content-between align-items-center mt-4" *ngIf="totalPages > 1">
            <button class="btn btn-outline-dark btn-sm rounded-pill px-3" [disabled]="page === 0" (click)="changerPage(page - 1)">Précédent</button>
            <span class="small text-secondary">Page {{ page + 1 }} / {{ totalPages }}</span>
            <button class="btn btn-orange btn-sm rounded-pill px-3" [disabled]="page + 1 >= totalPages" (click)="changerPage(page + 1)">Suivant</button>
          </nav>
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
  loading = true; error = '';
  page = 0; size = 9; totalPages = 0; totalElements = 0;
  typePrioritaire = '';
  filtres = { q: '', type: '', domaine: '', specialite: '', niveauComplexite: '' };

  constructor(private projetService: ProjetService, private route: ActivatedRoute) {}

  ngOnInit(): void {
    this.route.queryParamMap.subscribe(params => {
      this.filtres.domaine = params.get('domaine') || '';
      this.filtres.q = params.get('q') || '';
      this.syncSpecialites();
      this.charger();
    });
  }

  domainesParFamille(famille: string): DomainTaxonomy[] { return this.domaines.filter(d => d.family === famille); }
  onDomaineSelect(): void { this.filtres.specialite = ''; this.syncSpecialites(); this.page = 0; this.charger(); }
  syncSpecialites(): void { const found = this.domaines.find(d => d.name === this.filtres.domaine); this.specialitesDuDomaine = found ? [...found.specialties] : []; }
  setType(t: string): void { this.typePrioritaire = this.typePrioritaire === t ? '' : t; this.page = 0; this.charger(); }
  rechercher(): void { this.page = 0; this.charger(); }
  reinitialiser(): void { this.filtres = { q: '', type: '', domaine: '', specialite: '', niveauComplexite: '' }; this.typePrioritaire = ''; this.page = 0; this.charger(); }
  changerPage(p: number): void { this.page = p; this.charger(); }

  private priorityWeight(p: Projet): number {
    const tp = (p.type || '').toUpperCase();
    if (tp === 'PFE') return 1;
    if (tp === 'PFA') return 2;
    if (tp === 'RECHERCHE') return 3;
    return 4;
  }

  charger(): void {
    this.loading = true; this.error = '';
    this.projetService.listerPublies({
      page: this.page, size: this.size, q: this.filtres.q || undefined,
      type: this.typePrioritaire || undefined,
      domaine: this.filtres.domaine || undefined,
      specialite: this.filtres.specialite || undefined,
      niveauComplexite: this.filtres.niveauComplexite || undefined
    }).subscribe({
      next: (res) => {
        this.projets = [...res.content].sort((a, b) => {
          const diff = this.priorityWeight(a) - this.priorityWeight(b);
          return diff !== 0 ? diff : (b.annee || 0) - (a.annee || 0);
        });
        this.totalPages = res.totalPages;
        this.totalElements = res.totalElements;
        this.loading = false;
      },
      error: (err) => { this.error = err.message || 'Erreur chargement catalogue'; this.loading = false; }
    });
  }

  cardBackground(p: Projet): string {
    const img = p.imageCouverture || '/assets/projets/default.svg';
    return `linear-gradient(180deg, rgba(11,13,14,0.12) 0%, rgba(11,13,14,0.68) 100%), url('${img}')`;
  }

  complexityLabel(niveau?: string | null): string {
    switch ((niveau || '').toUpperCase()) {
      case 'STANDARD': return 'PFE Standard';
      case 'AVANCE': return 'PFE Avancé';
      default: return 'PFE Intermédiaire';
    }
  }

  partager(p: Projet): void {
    WhatsappUtil.share(`Projet ${p.type} FasoRelais : ${p.titre}`, `${window.location.origin}/projets/${p.id}`);
  }
}
