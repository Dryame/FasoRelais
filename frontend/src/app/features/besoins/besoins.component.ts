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
      <section class="sovereignty-banner">
        <span class="fr-badge mb-2" style="background:rgba(255,209,0,0.18);color:#FFD100;">
          <i class="bi bi-globe-africa"></i> Souveraineté numérique burkinabè
        </span>
        <h1>Besoins du terrain & <span class="hl">souveraineté numérique</span></h1>
        <p class="mb-0 opacity-75 small" style="max-width: 760px;">
          FasoRelais recense les problèmes réels des communes, coopératives, centres de santé et PME
          afin de construire des solutions hébergées localement, résilientes hors-ligne, adaptées aux
          langues nationales et protectrices des données du Burkina Faso.
        </p>
      </section>

      <div class="d-flex flex-wrap gap-2 mb-3">
        <button type="button" class="axe-pill" [class.active]="!axeSelectionne" (click)="filtrerAxe('')">
          <i class="bi bi-grid"></i> Tous les axes
        </button>
        <button type="button" class="axe-pill"
                *ngFor="let a of axes"
                [class.active]="axeSelectionne === a"
                (click)="filtrerAxe(a)">
          {{ a }}
        </button>
      </div>

      <div class="fr-card p-2 p-md-3 mb-4">
        <form (ngSubmit)="rechercher()" class="row g-2 align-items-center">
          <div class="col-12 col-md-8">
            <div class="input-group">
              <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
              <input class="form-control" name="q" [(ngModel)]="q" placeholder="Rechercher un besoin souverain (archives, santé, hors-ligne, paiement local...)" />
            </div>
          </div>
          <div class="col-12 col-md-4 d-flex gap-2">
            <button class="btn btn-yellow fw-bold flex-grow-1 rounded-pill" type="submit">Rechercher</button>
            <button class="btn btn-outline-secondary rounded-pill" type="button" (click)="reinitialiser()">Effacer</button>
          </div>
        </form>
      </div>

      <div *ngIf="loading" class="alert alert-light border text-center py-2">Chargement des besoins...</div>
      <div *ngIf="error" class="alert alert-danger py-2">{{ error }}</div>

      <div *ngIf="!loading && !error && besoins.length === 0" class="fr-card p-5 text-center text-secondary">
        <i class="bi bi-briefcase fs-1 d-block mb-2"></i>Aucun besoin ne correspond à ce filtre.
      </div>

      <div class="row g-3">
        <div class="col-12 col-lg-6" *ngFor="let b of besoins">
          <article class="need-card-sov h-100">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
              <div class="d-flex flex-wrap align-items-center gap-2">
                <span class="fr-badge fr-badge-success"><i class="bi bi-check-circle"></i> Vérifié</span>
                <span class="fr-badge fr-badge-warning" *ngIf="b.axeSouverainete">
                  <i class="bi bi-shield-lock"></i> {{ b.axeSouverainete }}
                </span>
              </div>
              <span class="small text-secondary" *ngIf="b.lieu"><i class="bi bi-geo-alt me-1"></i>{{ b.lieu }}</span>
            </div>

            <h2 class="h6 fw-bold font-heading mb-1">{{ b.titre }}</h2>
            <div class="small text-secondary mb-2" *ngIf="b.structureNom">
              <i class="bi bi-building me-1"></i><strong>{{ b.structureNom }}</strong>
              <span *ngIf="b.structureType"> · {{ b.structureType }}</span>
            </div>

            <div class="need-box-desc mb-3 flex-grow-1">{{ b.probleme }}</div>

            <div class="small text-secondary mb-2" *ngIf="b.contraintes">
              <strong>Contraintes & exigences :</strong> {{ b.contraintes }}
            </div>

            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 pt-2 border-top mt-auto">
              <div class="small">
                <ng-container *ngIf="b.structureContact">
                  <i class="bi bi-telephone me-1 text-success"></i><strong>Contact :</strong> {{ b.structureContact }}
                </ng-container>
                <span *ngIf="!b.structureContact" class="text-secondary">
                  <i class="bi bi-lock me-1"></i>Coordonnées protégées (accord requis)
                </span>
              </div>
              <div class="d-flex align-items-center gap-2">
                <code class="small text-secondary" *ngIf="b.codeSuivi">{{ b.codeSuivi }}</code>
                <a routerLink="/depot" class="btn btn-sm btn-black rounded-pill px-3">Proposer une solution</a>
              </div>
            </div>
          </article>
        </div>
      </div>

      <div class="d-flex justify-content-between align-items-center mt-4" *ngIf="totalPages > 1">
        <button class="btn btn-sm btn-outline-dark rounded-pill px-3" [disabled]="page === 0" (click)="changerPage(page - 1)">Précédent</button>
        <span class="small text-secondary">Page {{ page + 1 }} / {{ totalPages }}</span>
        <button class="btn btn-sm btn-outline-dark rounded-pill px-3" [disabled]="page + 1 >= totalPages" (click)="changerPage(page + 1)">Suivant</button>
      </div>
    </div>
  `
})
export class BesoinsComponent implements OnInit {
  besoins: Besoin[] = [];
  loading = true;
  error = '';
  q = '';
  axeSelectionne = '';
  page = 0;
  size = 12;
  totalPages = 0;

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

  filtrerAxe(axe: string): void {
    this.axeSelectionne = axe;
    this.page = 0;
    this.charger();
  }

  reinitialiser(): void {
    this.q = '';
    this.axeSelectionne = '';
    this.page = 0;
    this.charger();
  }

  changerPage(p: number): void { this.page = p; this.charger(); }

  charger(): void {
    this.loading = true;
    this.error = '';
    this.besoinService.listerOuverts(this.page, this.size, this.q, this.axeSelectionne).subscribe({
      next: (res) => {
        this.besoins = res.content;
        this.totalPages = res.totalPages;
        this.loading = false;
      },
      error: (err) => {
        this.error = err.message || 'Erreur chargement besoins';
        this.loading = false;
      }
    });
  }
}
