#!/usr/bin/env bash
set -euo pipefail

echo "==> Étape 13 : Frontend Administration (file d'attente Projets & Besoins)"

FE="frontend/src/app"
mkdir -p "$FE/core/services" "$FE/features/admin/dashboard"

# 1. AdminService
cat << 'TS' > "$FE/core/services/admin.service.ts"
import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { PageResponse } from '../models/api.model';
import { Projet } from '../models/projet.model';
import { Besoin } from '../models/besoin.model';

@Injectable({ providedIn: 'root' })
export class AdminService {
  constructor(private http: HttpClient) {}

  projetsEnAttente(page = 0, size = 50): Observable<PageResponse<Projet>> {
    const params = new HttpParams().set('page', page).set('size', size);
    return this.http.get<PageResponse<Projet>>(`${environment.apiUrl}/admin/projets/en-attente`, { params });
  }

  validerProjet(id: number): Observable<Projet> {
    return this.http.post<Projet>(`${environment.apiUrl}/admin/projets/${id}/valider`, {});
  }

  refuserProjet(id: number, motif: string): Observable<Projet> {
    return this.http.post<Projet>(`${environment.apiUrl}/admin/projets/${id}/refuser`, { motif });
  }

  besoinsEnAttente(page = 0, size = 50): Observable<PageResponse<Besoin>> {
    const params = new HttpParams().set('page', page).set('size', size);
    return this.http.get<PageResponse<Besoin>>(`${environment.apiUrl}/admin/besoins/en-attente`, { params });
  }

  validerBesoin(id: number): Observable<Besoin> {
    return this.http.post<Besoin>(`${environment.apiUrl}/admin/besoins/${id}/valider`, {});
  }

  refuserBesoin(id: number, motif: string): Observable<Besoin> {
    return this.http.post<Besoin>(`${environment.apiUrl}/admin/besoins/${id}/refuser`, { motif });
  }
}
TS

# 2. AdminDashboardComponent
cat << 'TS' > "$FE/features/admin/dashboard/dashboard.component.ts"
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router, RouterLink } from '@angular/router';
import { AuthService } from '../../../core/services/auth.service';
import { AdminService } from '../../../core/services/admin.service';
import { Projet } from '../../../core/models/projet.model';
import { Besoin } from '../../../core/models/besoin.model';
import { FileSizePipe } from '../../../shared/pipes/file-size.pipe';

@Component({
  selector: 'app-admin-dashboard',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink, FileSizePipe],
  template: `
    <div class="mobile-container">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
          <h1 class="h4 fw-bold mb-0">Administration FasoRelais</h1>
          <p class="small text-muted mb-0">Connecté : {{ auth.getEmail() }}</p>
        </div>
        <div class="d-flex gap-2">
          <a routerLink="/" class="btn btn-sm btn-outline-secondary">Site public</a>
          <button class="btn btn-sm btn-outline-danger" (click)="logout()">Déconnexion</button>
        </div>
      </div>

      <div *ngIf="feedback" class="alert alert-success alert-dismissible">
        {{ feedback }}
        <button type="button" class="btn-close" (click)="feedback = ''"></button>
      </div>
      <div *ngIf="error" class="alert alert-danger alert-dismissible">
        {{ error }}
        <button type="button" class="btn-close" (click)="error = ''"></button>
      </div>

      <!-- Onglets -->
      <ul class="nav nav-pills mb-4">
        <li class="nav-item">
          <button class="nav-link" [class.active]="tab === 'projets'" (click)="switchTab('projets')">
            Projets en attente
            <span class="badge bg-light text-dark ms-1">{{ projets.length }}</span>
          </button>
        </li>
        <li class="nav-item">
          <button class="nav-link" [class.active]="tab === 'besoins'" (click)="switchTab('besoins')">
            Besoins en attente
            <span class="badge bg-light text-dark ms-1">{{ besoins.length }}</span>
          </button>
        </li>
      </ul>

      <div *ngIf="loading" class="alert alert-light border text-center">Chargement de la file d’attente...</div>

      <!-- ================= ONGLET PROJETS ================= -->
      <ng-container *ngIf="!loading && tab === 'projets'">
        <div *ngIf="projets.length === 0" class="card p-4 text-center text-muted">
          Aucun projet en attente de validation.
        </div>

        <div class="card p-3 mb-3" *ngFor="let p of projets">
          <div class="d-flex flex-wrap justify-content-between align-items-start gap-2 mb-2">
            <div>
              <span class="badge badge-soft-primary me-2">{{ p.type }}</span>
              <span class="badge bg-warning text-dark">{{ p.statut }}</span>
            </div>
            <div class="small text-muted">
              <span *ngIf="p.taillePdf">PDF : {{ p.taillePdf | fileSize }}</span>
              <span *ngIf="p.annee"> · {{ p.annee }}</span>
            </div>
          </div>

          <h2 class="h6 fw-bold mb-1">{{ p.titre }}</h2>
          <div class="small text-muted mb-2">
            <div><strong>Auteur :</strong> {{ p.auteurNom }}</div>
            <div *ngIf="p.contactEmail"><strong>E-mail :</strong> {{ p.contactEmail }}</div>
            <div *ngIf="p.contactTelephone"><strong>Téléphone :</strong> {{ p.contactTelephone }}</div>
            <div *ngIf="p.encadrant"><strong>Encadrant :</strong> {{ p.encadrant }}</div>
            <div *ngIf="p.domaine || p.ville">
              <span *ngIf="p.domaine">{{ p.domaine }}</span>
              <span *ngIf="p.domaine && p.ville"> · </span>
              <span *ngIf="p.ville">{{ p.ville }}</span>
            </div>
          </div>

          <p class="small text-secondary mb-3" style="white-space: pre-line">{{ p.resume }}</p>

          <div class="row g-2 align-items-center">
            <div class="col-12 col-md-auto">
              <button class="btn btn-sm btn-success w-100" [disabled]="actionLoadingId === p.id" (click)="validerProjet(p)">
                Valider et publier
              </button>
            </div>
            <div class="col-12 col-md">
              <div class="input-group input-group-sm">
                <input
                  type="text"
                  class="form-control"
                  placeholder="Motif de refus (obligatoire pour refuser)"
                  [(ngModel)]="motifsProjet[p.id]"
                />
                <button
                  class="btn btn-outline-danger"
                  type="button"
                  [disabled]="actionLoadingId === p.id || !(motifsProjet[p.id] || '').trim()"
                  (click)="refuserProjet(p)"
                >
                  Refuser
                </button>
              </div>
            </div>
          </div>
        </div>
      </ng-container>

      <!-- ================= ONGLET BESOINS ================= -->
      <ng-container *ngIf="!loading && tab === 'besoins'">
        <div *ngIf="besoins.length === 0" class="card p-4 text-center text-muted">
          Aucun besoin en attente de vérification.
        </div>

        <div class="card p-3 mb-3" *ngFor="let b of besoins">
          <div class="d-flex flex-wrap justify-content-between align-items-start gap-2 mb-2">
            <div>
              <span class="badge bg-warning text-dark">{{ b.statut }}</span>
              <span class="small text-muted ms-2" *ngIf="b.codeSuivi">Code : <code>{{ b.codeSuivi }}</code></span>
            </div>
            <div class="small text-muted" *ngIf="b.lieu">Lieu : {{ b.lieu }}</div>
          </div>

          <h2 class="h6 fw-bold mb-1">{{ b.titre }}</h2>

          <div class="small text-muted mb-2">
            <div>
              <strong>Structure :</strong> {{ b.structureNom }}
              <span *ngIf="b.structureType">({{ b.structureType }})</span>
            </div>
            <div *ngIf="b.structureVille"><strong>Ville structure :</strong> {{ b.structureVille }}</div>
            <div *ngIf="b.structureContact">
              <strong>Contact (visible admin) :</strong> {{ b.structureContact }}
            </div>
            <div class="text-secondary">
              Consentement affichage public : {{ b.consentementAffichageCoordonnees ? 'Oui' : 'Non' }}
            </div>
          </div>

          <p class="small text-secondary mb-2" style="white-space: pre-line">{{ b.probleme }}</p>
          <div class="small text-muted mb-3" *ngIf="b.contraintes">
            <strong>Contraintes :</strong> {{ b.contraintes }}
          </div>

          <div class="row g-2 align-items-center">
            <div class="col-12 col-md-auto">
              <button class="btn btn-sm btn-success w-100" [disabled]="actionLoadingId === b.id" (click)="validerBesoin(b)">
                Vérifier et ouvrir
              </button>
            </div>
            <div class="col-12 col-md">
              <div class="input-group input-group-sm">
                <input
                  type="text"
                  class="form-control"
                  placeholder="Motif de refus (obligatoire pour refuser)"
                  [(ngModel)]="motifsBesoin[b.id]"
                />
                <button
                  class="btn btn-outline-danger"
                  type="button"
                  [disabled]="actionLoadingId === b.id || !(motifsBesoin[b.id] || '').trim()"
                  (click)="refuserBesoin(b)"
                >
                  Refuser
                </button>
              </div>
            </div>
          </div>
        </div>
      </ng-container>
    </div>
  `
})
export class AdminDashboardComponent implements OnInit {
  tab: 'projets' | 'besoins' = 'projets';
  loading = true;
  actionLoadingId: number | null = null;
  feedback = '';
  error = '';

  projets: Projet[] = [];
  besoins: Besoin[] = [];

  motifsProjet: Record<number, string> = {};
  motifsBesoin: Record<number, string> = {};

  constructor(
    public auth: AuthService,
    private adminService: AdminService,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.chargerTout();
  }

  switchTab(tab: 'projets' | 'besoins'): void {
    this.tab = tab;
  }

  chargerTout(): void {
    this.loading = true;
    this.error = '';
    this.adminService.projetsEnAttente().subscribe({
      next: (res) => {
        this.projets = res.content;
      },
      error: (err) => (this.error = err.message || 'Erreur chargement projets')
    });
    this.adminService.besoinsEnAttente().subscribe({
      next: (res) => {
        this.besoins = res.content;
        this.loading = false;
      },
      error: (err) => {
        this.error = err.message || 'Erreur chargement besoins';
        this.loading = false;
      }
    });
  }

  validerProjet(p: Projet): void {
    this.actionLoadingId = p.id;
    this.error = '';
    this.feedback = '';
    this.adminService.validerProjet(p.id).subscribe({
      next: () => {
        this.projets = this.projets.filter(x => x.id !== p.id);
        this.feedback = `Projet « ${p.titre} » validé et publié.`;
        this.actionLoadingId = null;
      },
      error: (err) => {
        this.error = err.message || 'Erreur lors de la validation';
        this.actionLoadingId = null;
      }
    });
  }

  refuserProjet(p: Projet): void {
    const motif = (this.motifsProjet[p.id] || '').trim();
    if (!motif) {
      this.error = 'Le motif de refus est obligatoire.';
      return;
    }
    this.actionLoadingId = p.id;
    this.error = '';
    this.feedback = '';
    this.adminService.refuserProjet(p.id, motif).subscribe({
      next: () => {
        this.projets = this.projets.filter(x => x.id !== p.id);
        this.feedback = `Projet « ${p.titre} » refusé.`;
        this.actionLoadingId = null;
      },
      error: (err) => {
        this.error = err.message || 'Erreur lors du refus';
        this.actionLoadingId = null;
      }
    });
  }

  validerBesoin(b: Besoin): void {
    this.actionLoadingId = b.id;
    this.error = '';
    this.feedback = '';
    this.adminService.validerBesoin(b.id).subscribe({
      next: () => {
        this.besoins = this.besoins.filter(x => x.id !== b.id);
        this.feedback = `Besoin « ${b.titre} » vérifié et ouvert.`;
        this.actionLoadingId = null;
      },
      error: (err) => {
        this.error = err.message || 'Erreur lors de la vérification';
        this.actionLoadingId = null;
      }
    });
  }

  refuserBesoin(b: Besoin): void {
    const motif = (this.motifsBesoin[b.id] || '').trim();
    if (!motif) {
      this.error = 'Le motif de refus est obligatoire.';
      return;
    }
    this.actionLoadingId = b.id;
    this.error = '';
    this.feedback = '';
    this.adminService.refuserBesoin(b.id, motif).subscribe({
      next: () => {
        this.besoins = this.besoins.filter(x => x.id !== b.id);
        this.feedback = `Besoin « ${b.titre} » refusé.`;
        this.actionLoadingId = null;
      },
      error: (err) => {
        this.error = err.message || 'Erreur lors du refus';
        this.actionLoadingId = null;
      }
    });
  }

  logout(): void {
    this.auth.logout();
    this.router.navigate(['/admin/login']);
  }
}
TS

echo "==> Build Angular de vérification..."
(cd frontend && npm run build)

echo "==> Étape 13 terminée avec succès : Administration complète."
