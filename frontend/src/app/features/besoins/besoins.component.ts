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
      <div class="fr-section-header mb-3">
        <div>
          <h1 class="fr-section-title">Besoins du terrain</h1>
          <p class="fr-section-sub">Problèmes réels vérifiés par l’administration</p>
        </div>
        <a routerLink="/depot" class="btn btn-primary btn-sm">
          <i class="bi bi-plus-lg me-1"></i>Proposer un besoin
        </a>
      </div>

      <div class="fr-card p-2 p-md-3 mb-3 d-flex flex-wrap align-items-center justify-content-between gap-2">
        <span class="small text-secondary">
          <i class="bi bi-info-circle text-primary me-1"></i>
          Les sujets PFE 2026 (IA, Blockchain, IoT, Web) sont classés dans le <strong>catalogue</strong>.
        </span>
        <a routerLink="/catalogue" class="btn btn-sm btn-outline-primary">Ouvrir le catalogue</a>
      </div>

      <div class="fr-card p-2 p-md-3 mb-3">
        <form (ngSubmit)="rechercher()" class="row g-2 align-items-center">
          <div class="col-12 col-md-8">
            <div class="input-group">
              <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
              <input class="form-control" name="q" [(ngModel)]="q" placeholder="Rechercher un besoin (stocks, santé, structure, lieu...)" />
            </div>
          </div>
          <div class="col-12 col-md-4 d-flex gap-2">
            <button class="btn btn-primary flex-grow-1" type="submit">Rechercher</button>
            <button class="btn btn-outline-secondary" type="button" (click)="q=''; rechercher()">Effacer</button>
          </div>
        </form>
      </div>

      <div *ngIf="loading" class="alert alert-light border text-center py-2">Chargement...</div>
      <div *ngIf="error" class="alert alert-danger py-2">{{ error }}</div>

      <div *ngIf="!loading && !error && besoins.length === 0" class="fr-card p-4 text-center text-secondary small">
        <i class="bi bi-briefcase fs-3 d-block mb-1"></i>Aucun besoin ouvert pour le moment.
      </div>

      <div class="d-grid gap-3">
        <article class="fr-card fr-card-hover need-card" *ngFor="let b of besoins">
          <div class="row g-3 align-items-start">
            <!-- Colonne principale -->
            <div class="col-12 col-lg-8">
              <div class="d-flex flex-wrap align-items-center gap-2 mb-1">
                <span class="fr-badge fr-badge-success"><i class="bi bi-check-circle"></i> Vérifié</span>
                <span class="fr-badge fr-badge-neutral" *ngIf="b.codeSuivi"><i class="bi bi-hash"></i>{{ b.codeSuivi }}</span>
                <span class="small text-secondary" *ngIf="b.lieu"><i class="bi bi-geo-alt me-1"></i>{{ b.lieu }}</span>
              </div>

              <h2 class="h6 fw-bold font-heading mb-1">{{ b.titre }}</h2>
              <div class="small text-secondary mb-2" *ngIf="b.structureNom">
                <i class="bi bi-building me-1"></i>{{ b.structureNom }}
                <span *ngIf="b.structureType"> · {{ b.structureType }}</span>
              </div>

              <div class="need-problem-box">
                <div class="fw-semibold small text-uppercase text-secondary mb-1" style="font-size:0.68rem;">Problème constaté</div>
                {{ b.probleme }}
              </div>

              <div class="mt-2 small text-secondary" *ngIf="b.contraintes">
                <strong>Contraintes :</strong> {{ b.contraintes }}
              </div>
            </div>

            <!-- Colonne latérale -->
            <div class="col-12 col-lg-4 d-grid gap-2">
              <div class="fr-meta-box">
                <div class="text-secondary small mb-1">Contact structure</div>
                <div *ngIf="b.structureContact" class="fw-semibold small">
                  <i class="bi bi-telephone text-success me-1"></i>{{ b.structureContact }}
                </div>
                <div *ngIf="!b.structureContact" class="small text-secondary">
                  <i class="bi bi-lock me-1"></i>Masqué (accord requis)
                </div>
              </div>

              <a routerLink="/depot" class="btn btn-sm btn-primary w-100">
                <i class="bi bi-send me-1"></i>Proposer une solution
              </a>
            </div>
          </div>
        </article>
      </div>

      <div class="d-flex justify-content-between align-items-center mt-3" *ngIf="totalPages > 1">
        <button class="btn btn-sm btn-outline-secondary" [disabled]="page === 0" (click)="changerPage(page - 1)">Précédent</button>
        <span class="small text-secondary">Page {{ page + 1 }} / {{ totalPages }}</span>
        <button class="btn btn-sm btn-outline-secondary" [disabled]="page + 1 >= totalPages" (click)="changerPage(page + 1)">Suivant</button>
      </div>
    </div>
  `
})
export class BesoinsComponent implements OnInit {
  besoins: Besoin[] = [];
  loading = true;
  error = '';
  q = '';
  page = 0;
  size = 8;
  totalPages = 0;

  constructor(private besoinService: BesoinService) {}

  ngOnInit(): void { this.charger(); }
  rechercher(): void { this.page = 0; this.charger(); }
  changerPage(p: number): void { this.page = p; this.charger(); }

  charger(): void {
    this.loading = true;
    this.error = '';
    this.besoinService.listerOuverts(this.page, this.size, this.q).subscribe({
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
