#!/usr/bin/env bash
set -euo pipefail

echo "==> Étape 11 : Catalogue + Fiche projet + PDF + WhatsApp"

FE="frontend/src/app"
mkdir -p "$FE/features/catalogue" "$FE/features/projet-detail"

# 1. CatalogueComponent complet
cat << 'TS' > "$FE/features/catalogue/catalogue.component.ts"
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { ProjetService } from '../../core/services/projet.service';
import { Projet } from '../../core/models/projet.model';
import { FileSizePipe } from '../../shared/pipes/file-size.pipe';
import { WhatsappUtil } from '../../shared/utils/whatsapp.util';

@Component({
  selector: 'app-catalogue',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink, FileSizePipe],
  template: `
    <div class="mobile-container">
      <div class="d-flex justify-content-between align-items-center mb-3">
        <div>
          <h1 class="h4 fw-bold mb-0">Catalogue des projets</h1>
          <p class="small text-muted mb-0">PFE, PFA et recherche validés</p>
        </div>
        <a routerLink="/depot" class="btn btn-sm btn-primary">Déposer</a>
      </div>

      <!-- Filtres -->
      <div class="card p-3 mb-4">
        <form (ngSubmit)="rechercher()" class="row g-2">
          <div class="col-12">
            <input
              type="text"
              class="form-control"
              name="q"
              [(ngModel)]="filtres.q"
              placeholder="Rechercher par titre, résumé ou domaine..."
            />
          </div>
          <div class="col-6 col-md-3">
            <select class="form-select" name="type" [(ngModel)]="filtres.type">
              <option value="">Tous les types</option>
              <option value="PFE">PFE</option>
              <option value="PFA">PFA</option>
              <option value="RECHERCHE">Recherche</option>
            </select>
          </div>
          <div class="col-6 col-md-3">
            <input
              type="text"
              class="form-control"
              name="domaine"
              [(ngModel)]="filtres.domaine"
              placeholder="Domaine (ex: Agriculture)"
            />
          </div>
          <div class="col-6 col-md-2">
            <input
              type="number"
              class="form-control"
              name="annee"
              [(ngModel)]="filtres.annee"
              placeholder="Année"
              min="2000"
              max="2100"
            />
          </div>
          <div class="col-6 col-md-2">
            <input
              type="text"
              class="form-control"
              name="ville"
              [(ngModel)]="filtres.ville"
              placeholder="Ville"
            />
          </div>
          <div class="col-12 d-flex gap-2 mt-2">
            <button type="submit" class="btn btn-primary flex-grow-1">Rechercher</button>
            <button type="button" class="btn btn-outline-secondary" (click)="reinitialiser()">
              Réinitialiser
            </button>
          </div>
        </form>
      </div>

      <div *ngIf="loading" class="alert alert-light border text-center">Chargement...</div>
      <div *ngIf="error" class="alert alert-danger">{{ error }}</div>

      <div *ngIf="!loading && !error && projets.length === 0" class="card p-4 text-center text-muted">
        Aucun projet ne correspond à votre recherche.
      </div>

      <div class="row g-3">
        <div class="col-12 col-md-6" *ngFor="let p of projets">
          <div class="card p-3 h-100 d-flex flex-column">
            <div class="d-flex justify-content-between align-items-start mb-2">
              <span class="badge badge-soft-primary">{{ p.type }}</span>
              <span class="small text-muted" *ngIf="p.annee">{{ p.annee }}</span>
            </div>
            <h2 class="h6 fw-bold mb-1">{{ p.titre }}</h2>
            <div class="small text-muted mb-2">
              {{ p.auteurNom }}<span *ngIf="p.encadrant"> · Encadrant : {{ p.encadrant }}</span>
            </div>
            <div class="small text-muted mb-2" *ngIf="p.domaine || p.ville">
              <span *ngIf="p.domaine">{{ p.domaine }}</span>
              <span *ngIf="p.domaine && p.ville"> · </span>
              <span *ngIf="p.ville">{{ p.ville }}</span>
            </div>
            <p class="small text-secondary text-truncate-3 mb-3">{{ p.resume }}</p>
            <div class="mt-auto d-flex flex-wrap gap-2 align-items-center">
              <a [routerLink]="['/projets', p.id]" class="btn btn-sm btn-primary">Voir la fiche</a>
              <button type="button" class="btn btn-sm btn-outline-success" (click)="partager(p)">
                WhatsApp
              </button>
              <span class="small text-muted ms-auto" *ngIf="p.taillePdf">
                {{ p.taillePdf | fileSize }}
              </span>
            </div>
          </div>
        </div>
      </div>

      <!-- Pagination -->
      <div class="d-flex justify-content-between align-items-center mt-4" *ngIf="totalPages > 1">
        <button class="btn btn-sm btn-outline-secondary" [disabled]="page === 0" (click)="changerPage(page - 1)">
          Précédent
        </button>
        <span class="small text-muted">Page {{ page + 1 }} / {{ totalPages }}</span>
        <button class="btn btn-sm btn-outline-secondary" [disabled]="page + 1 >= totalPages" (click)="changerPage(page + 1)">
          Suivant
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
  size = 6;
  totalElements = 0;
  totalPages = 0;

  filtres = {
    q: '',
    type: '',
    domaine: '',
    annee: null as number | null,
    ville: ''
  };

  constructor(private projetService: ProjetService) {}

  ngOnInit(): void {
    this.charger();
  }

  rechercher(): void {
    this.page = 0;
    this.charger();
  }

  reinitialiser(): void {
    this.filtres = { q: '', type: '', domaine: '', annee: null, ville: '' };
    this.page = 0;
    this.charger();
  }

  changerPage(newPage: number): void {
    this.page = newPage;
    this.charger();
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
      annee: this.filtres.annee,
      ville: this.filtres.ville || undefined
    }).subscribe({
      next: (res) => {
        this.projets = res.content;
        this.totalElements = res.totalElements;
        this.totalPages = res.totalPages;
        this.loading = false;
      },
      error: (err) => {
        this.error = err.message || 'Erreur lors du chargement du catalogue';
        this.loading = false;
      }
    });
  }

  partager(p: Projet): void {
    const url = `${window.location.origin}/projets/${p.id}`;
    WhatsappUtil.share(`Projet FasoRelais (${p.type}) : ${p.titre}`, url);
  }
}
TS

# 2. ProjetDetailComponent
cat << 'TS' > "$FE/features/projet-detail/projet-detail.component.ts"
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { ProjetService } from '../../core/services/projet.service';
import { Projet } from '../../core/models/projet.model';
import { FileSizePipe } from '../../shared/pipes/file-size.pipe';
import { WhatsappUtil } from '../../shared/utils/whatsapp.util';

@Component({
  selector: 'app-projet-detail',
  standalone: true,
  imports: [CommonModule, RouterLink, FileSizePipe],
  template: `
    <div class="mobile-container">
      <div class="mb-3">
        <a routerLink="/catalogue" class="small text-decoration-none">&larr; Retour au catalogue</a>
      </div>

      <div *ngIf="loading" class="alert alert-light border text-center">Chargement de la fiche...</div>
      <div *ngIf="error" class="alert alert-danger">{{ error }}</div>

      <ng-container *ngIf="projet">
        <div class="card p-4 mb-4">
          <div class="d-flex flex-wrap justify-content-between align-items-start gap-2 mb-2">
            <span class="badge badge-soft-primary">{{ projet.type }}</span>
            <span class="small text-muted" *ngIf="projet.annee">Année {{ projet.annee }}</span>
          </div>

          <h1 class="h4 fw-bold mb-2">{{ projet.titre }}</h1>

          <div class="text-muted small mb-3">
            <div><strong>Auteur :</strong> {{ projet.auteurNom }}</div>
            <div *ngIf="projet.encadrant"><strong>Encadrant :</strong> {{ projet.encadrant }}</div>
            <div *ngIf="projet.domaine"><strong>Domaine :</strong> {{ projet.domaine }}</div>
            <div *ngIf="projet.ville"><strong>Ville :</strong> {{ projet.ville }}</div>
          </div>

          <div class="mb-4" *ngIf="projet.resume">
            <h2 class="h6 fw-semibold">Résumé</h2>
            <p class="text-secondary mb-0" style="white-space: pre-line">{{ projet.resume }}</p>
          </div>

          <div class="d-flex flex-wrap gap-2 align-items-center">
            <a
              *ngIf="projet.pdfDisponible && projet.pdfUrl"
              [href]="pdfUrl(projet.id)"
              target="_blank"
              rel="noopener"
              class="btn btn-primary"
            >
              Ouvrir le PDF
              <span class="small opacity-75 ms-1" *ngIf="projet.taillePdf">
                ({{ projet.taillePdf | fileSize }})
              </span>
            </a>

            <button type="button" class="btn btn-outline-success" (click)="partager()">
              Partager sur WhatsApp
            </button>
          </div>
        </div>

        <div class="card p-4" *ngIf="projet.contactEmail || projet.contactTelephone">
          <h2 class="h6 fw-semibold mb-2">Contact (avec accord de l’auteur)</h2>
          <p class="mb-1 small" *ngIf="projet.contactEmail">
            E-mail : <a [href]="'mailto:' + projet.contactEmail">{{ projet.contactEmail }}</a>
          </p>
          <p class="mb-0 small" *ngIf="projet.contactTelephone">
            Téléphone : <span>{{ projet.contactTelephone }}</span>
          </p>
        </div>
      </ng-container>
    </div>
  `
})
export class ProjetDetailComponent implements OnInit {
  projet?: Projet;
  loading = true;
  error = '';

  constructor(
    private route: ActivatedRoute,
    private projetService: ProjetService
  ) {}

  ngOnInit(): void {
    const idParam = this.route.snapshot.paramMap.get('id');
    const id = Number(idParam);
    if (!idParam || Number.isNaN(id)) {
      this.error = 'Identifiant de projet invalide';
      this.loading = false;
      return;
    }
    this.projetService.consulterPublie(id).subscribe({
      next: (p) => {
        this.projet = p;
        this.loading = false;
      },
      error: (err) => {
        this.error = err.message || 'Projet introuvable ou non publié';
        this.loading = false;
      }
    });
  }

  pdfUrl(id: number): string {
    return this.projetService.pdfUrl(id);
  }

  partager(): void {
    if (!this.projet) return;
    const url = `${window.location.origin}/projets/${this.projet.id}`;
    WhatsappUtil.share(`Projet FasoRelais (${this.projet.type}) : ${this.projet.titre}`, url);
  }
}
TS

# 3. Mise à jour des routes (ajout de projets/:id)
cat << 'TS' > "$FE/app.routes.ts"
import { Routes } from '@angular/router';
import { AccueilComponent } from './features/accueil/accueil.component';
import { InformationsComponent } from './features/informations/informations.component';
import { AdminLoginComponent } from './features/admin/login/login.component';
import { adminGuard } from './core/guards/admin.guard';

export const routes: Routes = [
  { path: '', component: AccueilComponent },
  { path: 'informations', component: InformationsComponent },
  { path: 'admin/login', component: AdminLoginComponent },
  {
    path: 'catalogue',
    loadComponent: () => import('./features/catalogue/catalogue.component').then(m => m.CatalogueComponent)
  },
  {
    path: 'projets/:id',
    loadComponent: () => import('./features/projet-detail/projet-detail.component').then(m => m.ProjetDetailComponent)
  },
  {
    path: 'besoins',
    loadComponent: () => import('./features/besoins/besoins.component').then(m => m.BesoinsComponent)
  },
  {
    path: 'depot',
    loadComponent: () => import('./features/depot/depot.component').then(m => m.DepotComponent)
  },
  {
    path: 'admin',
    canActivate: [adminGuard],
    loadComponent: () => import('./features/admin/dashboard/dashboard.component').then(m => m.AdminDashboardComponent)
  },
  { path: '**', redirectTo: '' }
];
TS

echo "==> Build Angular de vérification..."
(cd frontend && npm run build)

echo "==> Étape 11 terminée avec succès."
