import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { BesoinService } from '../../core/services/besoin.service';
import { Besoin } from '../../core/models/besoin.model';

@Component({
  selector: 'app-besoins',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  template: `
    <div class="page-wrap">
      
      <div class="clean-header mb-3">
        <div>
          <span class="fr-badge fr-badge-primary mb-1">Besoins réels du terrain · 6 par page</span>
          <h1>Besoins &amp; <span class="hl">souveraineté numérique</span></h1>
          <p>Cliquez sur « Consulter » pour afficher les détails complets dans le panneau latéral.</p>
        </div>
        <a routerLink="/depot" class="btn btn-orange rounded-pill px-4"><i class="bi bi-plus-lg me-1"></i>Proposer un besoin</a>
      </div>

      <!-- Barre de filtres organisée -->
      <div class="fr-card p-3 mb-4">
        <div class="row g-2 align-items-center">
          <div class="col-12 col-lg-5">
            <input class="form-control" name="q" [(ngModel)]="q" (keyup.enter)="rechercher()" placeholder="Rechercher un besoin..." />
          </div>
          <div class="col-12 col-lg-4">
            <select class="form-select" name="axe" [(ngModel)]="axeSelectionne" (ngModelChange)="filtrerAxe(axeSelectionne)">
              <option value="">Tous les axes de souveraineté</option>
              <option *ngFor="let a of axes" [value]="a">{{ a }}</option>
            </select>
          </div>
          <div class="col-12 col-lg-3 d-flex gap-2">
            <button class="btn btn-orange flex-grow-1" (click)="rechercher()">Filtrer</button>
            <button class="btn btn-outline-secondary" (click)="reinitialiser()">Effacer</button>
          </div>
        </div>
      </div>

      <div *ngIf="loading" class="fr-card p-4 text-center text-secondary">Chargement des besoins...</div>
      <div *ngIf="error" class="alert alert-danger py-2">{{ error }}</div>

      <div class="row g-3">
        <div [class.col-12]="!besoinSelectionne" [class.col-lg-8]="besoinSelectionne">
          <div class="row g-3">
            <div [class.col-12]="!besoinSelectionne" [class.col-md-6]="!besoinSelectionne" [class.col-lg-4]="!besoinSelectionne" [class.col-md-6]="besoinSelectionne" *ngFor="let b of besoins">
              <article class="need-compact">
                <div class="d-flex justify-content-between align-items-center mb-2">
                  <span class="need-ref">{{ b.codeSuivi }}</span>
                  <span class="fr-badge fr-badge-primary">Vérifié</span>
                </div>

                <h2 class="h6 fw-bold mb-2">{{ b.titre }}</h2>

                <div class="small text-secondary mb-3">
                  <i class="bi bi-building me-1"></i>{{ b.structureNom }}
                  <span *ngIf="b.lieu"> · {{ b.lieu }}</span>
                </div>

                <div class="mt-auto d-flex justify-content-between align-items-center pt-2 border-top">
                  <span class="small text-secondary text-truncate" style="max-width:60%;" *ngIf="b.axeSouverainete">
                    {{ b.axeSouverainete }}
                  </span>
                  <button type="button" class="btn btn-black btn-sm rounded-pill px-3" (click)="selectionner(b)">
                    Consulter
                  </button>
                </div>
              </article>
            </div>
          </div>

          <div class="d-flex justify-content-between align-items-center mt-4" *ngIf="totalPages > 1">
            <button class="btn btn-outline-dark btn-sm rounded-pill px-3" [disabled]="page === 0" (click)="changerPage(page - 1)">Précédent</button>
            <span class="small text-secondary">Page {{ page + 1 }} / {{ totalPages }} (6 par page)</span>
            <button class="btn btn-orange btn-sm rounded-pill px-3" [disabled]="page + 1 >= totalPages" (click)="changerPage(page + 1)">Suivant</button>
          </div>
        </div>

        <!-- Panneau latéral réduit -->
        <div class="col-12 col-lg-4" *ngIf="besoinSelectionne">
          <aside class="side-detail-panel">
            <div class="d-flex justify-content-between align-items-start mb-2">
              <div>
                <span class="need-ref mb-1 d-inline-block">{{ besoinSelectionne.codeSuivi }}</span>
                <h3 class="h6 fw-bold mb-1">{{ besoinSelectionne.titre }}</h3>
                <div class="small text-secondary">{{ besoinSelectionne.structureNom }}</div>
              </div>
              <button type="button" class="btn btn-outline-secondary btn-sm rounded-circle" (click)="besoinSelectionne = null">
                <i class="bi bi-x-lg"></i>
              </button>
            </div>

            <div class="fr-meta-box mb-2">
              <div class="small fw-bold text-uppercase" style="color:var(--fr-orange);font-size:0.68rem;">Problème constaté</div>
              <p class="small mb-0 mt-1">{{ besoinSelectionne.probleme }}</p>
            </div>

            <div class="fr-meta-box mb-2" *ngIf="besoinSelectionne.contraintes">
              <div class="small fw-bold text-uppercase" style="color:var(--fr-orange);font-size:0.68rem;">Contraintes</div>
              <p class="small mb-0 mt-1">{{ besoinSelectionne.contraintes }}</p>
            </div>

            <div class="fr-meta-box mb-2">
              <div class="small fw-bold text-uppercase" style="color:var(--fr-orange);font-size:0.68rem;">Contact structure</div>
              <div class="small mt-1" *ngIf="besoinSelectionne.structureContact">{{ besoinSelectionne.structureContact }}</div>
              <div class="small text-secondary mt-1" *ngIf="!besoinSelectionne.structureContact">Coordonnées non publiées</div>
            </div>

            <a routerLink="/depot" class="btn btn-orange btn-sm w-100 rounded-pill">Proposer une solution PFE</a>
          </aside>
        </div>
      </div>
    </div>
  `
})
export class BesoinsComponent implements OnInit {
  besoins: Besoin[] = [];
  besoinSelectionne: Besoin | null = null;
  loading = true; error = ''; q = ''; axeSelectionne = '';
  page = 0; size = 6; totalPages = 0;

  axes = [
    'Données & Gouvernance locale',
    'Réseaux ruraux & Connectivité',
    'Santé numérique & Protection des données',
    'Inclusion & Langues nationales',
    'Cloud souverain & Hébergement',
    'Cybersécurité & Infrastructures critiques',
    'Identité & Paiement local'
  ];

  constructor(private besoinService: BesoinService) {}

  ngOnInit(): void { this.charger(); }
  rechercher(): void { this.page = 0; this.charger(); }
  filtrerAxe(axe: string): void { this.axeSelectionne = axe; this.page = 0; this.charger(); }
  reinitialiser(): void { this.q = ''; this.axeSelectionne = ''; this.page = 0; this.charger(); }
  changerPage(p: number): void { this.page = p; this.charger(); }
  selectionner(b: Besoin): void { this.besoinSelectionne = b; }

  charger(): void {
    this.loading = true; this.error = '';
    this.besoinService.listerOuverts(this.page, this.size, this.q, this.axeSelectionne).subscribe({
      next: (res) => {
        this.besoins = res.content;
        this.totalPages = res.totalPages;
        this.loading = false;
      },
      error: (err) => { this.error = err.message || 'Erreur chargement besoins'; this.loading = false; }
    });
  }
}
