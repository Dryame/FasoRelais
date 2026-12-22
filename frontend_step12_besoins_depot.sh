#!/usr/bin/env bash
set -euo pipefail

echo "==> Étape 12 : Frontend Besoins ouverts + Dépôt Projet/Besoin"

FE="frontend/src/app"
mkdir -p "$FE/features/besoins" "$FE/features/depot"

# ------------------------------------------------------------
# 1. Mise à jour ProjetService (ajout deposer)
# ------------------------------------------------------------
cat << 'TS' > "$FE/core/services/projet.service.ts"
import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { PageResponse } from '../models/api.model';
import { Projet } from '../models/projet.model';

export interface ProjetFiltres {
  page?: number;
  size?: number;
  q?: string;
  type?: string;
  domaine?: string;
  annee?: number | null;
  ville?: string;
}

@Injectable({ providedIn: 'root' })
export class ProjetService {
  constructor(private http: HttpClient) {}

  listerPublies(filtres: ProjetFiltres = {}): Observable<PageResponse<Projet>> {
    let params = new HttpParams();
    Object.entries(filtres).forEach(([k, v]) => {
      if (v !== undefined && v !== null && v !== '') {
        params = params.set(k, String(v));
      }
    });
    return this.http.get<PageResponse<Projet>>(`${environment.apiUrl}/projets`, { params });
  }

  consulterPublie(id: number): Observable<Projet> {
    return this.http.get<Projet>(`${environment.apiUrl}/projets/${id}`);
  }

  deposer(formData: FormData): Observable<Projet> {
    return this.http.post<Projet>(`${environment.apiUrl}/projets`, formData);
  }

  pdfUrl(id: number): string {
    return `${environment.apiUrl}/projets/${id}/pdf`;
  }
}
TS

# ------------------------------------------------------------
# 2. Mise à jour BesoinService (ajout deposer)
# ------------------------------------------------------------
cat << 'TS' > "$FE/core/services/besoin.service.ts"
import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { PageResponse } from '../models/api.model';
import { Besoin } from '../models/besoin.model';

export interface BesoinDepotPayload {
  titre: string;
  probleme: string;
  lieu?: string;
  contraintes?: string;
  structureNom: string;
  structureType: string;
  structureVille?: string;
  structureContact?: string;
  consentementAffichageCoordonnees: boolean;
}

@Injectable({ providedIn: 'root' })
export class BesoinService {
  constructor(private http: HttpClient) {}

  listerOuverts(page = 0, size = 10, q?: string): Observable<PageResponse<Besoin>> {
    let params = new HttpParams().set('page', page).set('size', size);
    if (q && q.trim()) params = params.set('q', q.trim());
    return this.http.get<PageResponse<Besoin>>(`${environment.apiUrl}/besoins`, { params });
  }

  consulterOuvert(id: number): Observable<Besoin> {
    return this.http.get<Besoin>(`${environment.apiUrl}/besoins/${id}`);
  }

  deposer(payload: BesoinDepotPayload): Observable<Besoin> {
    return this.http.post<Besoin>(`${environment.apiUrl}/besoins`, payload);
  }
}
TS

# ------------------------------------------------------------
# 3. BesoinsComponent complet
# ------------------------------------------------------------
cat << 'TS' > "$FE/features/besoins/besoins.component.ts"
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
    <div class="mobile-container">
      <div class="d-flex justify-content-between align-items-center mb-3">
        <div>
          <h1 class="h4 fw-bold mb-0">Besoins du terrain</h1>
          <p class="small text-muted mb-0">Problèmes réels vérifiés par l’administration</p>
        </div>
        <a routerLink="/depot" class="btn btn-sm btn-primary">Proposer un besoin</a>
      </div>

      <div class="card p-3 mb-4">
        <form (ngSubmit)="rechercher()" class="d-flex gap-2">
          <input
            type="text"
            class="form-control"
            name="q"
            [(ngModel)]="q"
            placeholder="Rechercher un besoin (titre, problème, lieu)..."
          />
          <button class="btn btn-primary" type="submit">Chercher</button>
        </form>
      </div>

      <div *ngIf="loading" class="alert alert-light border text-center">Chargement...</div>
      <div *ngIf="error" class="alert alert-danger">{{ error }}</div>

      <div *ngIf="!loading && !error && besoins.length === 0" class="card p-4 text-center text-muted">
        Aucun besoin ouvert pour le moment.
      </div>

      <div class="row g-3">
        <div class="col-12" *ngFor="let b of besoins">
          <div class="card p-3">
            <div class="d-flex flex-wrap justify-content-between align-items-start gap-2 mb-2">
              <span class="badge badge-soft-success">Besoin vérifié / ouvert</span>
              <span class="small text-muted" *ngIf="b.lieu">Lieu : {{ b.lieu }}</span>
            </div>

            <h2 class="h6 fw-bold mb-1">{{ b.titre }}</h2>
            <div class="small text-muted mb-2" *ngIf="b.structureNom">
              {{ b.structureNom }}
              <span *ngIf="b.structureType">({{ b.structureType }})</span>
              <span *ngIf="b.structureVille"> · {{ b.structureVille }}</span>
            </div>

            <p class="small text-secondary mb-2" style="white-space: pre-line">{{ b.probleme }}</p>

            <div class="small text-muted mb-2" *ngIf="b.contraintes">
              <strong>Contraintes :</strong> {{ b.contraintes }}
            </div>

            <div class="small text-muted mb-2" *ngIf="b.codeSuivi">
              <strong>Code de suivi :</strong> <code>{{ b.codeSuivi }}</code>
            </div>

            <div class="small mt-2" *ngIf="b.structureContact">
              <strong>Contact structure :</strong> {{ b.structureContact }}
            </div>
            <div class="small text-muted mt-1" *ngIf="!b.structureContact">
              Coordonnées masquées (accord de la structure requis).
            </div>
          </div>
        </div>
      </div>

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
export class BesoinsComponent implements OnInit {
  besoins: Besoin[] = [];
  loading = true;
  error = '';
  q = '';
  page = 0;
  size = 8;
  totalPages = 0;

  constructor(private besoinService: BesoinService) {}

  ngOnInit(): void {
    this.charger();
  }

  rechercher(): void {
    this.page = 0;
    this.charger();
  }

  changerPage(p: number): void {
    this.page = p;
    this.charger();
  }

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
        this.error = err.message || 'Erreur lors du chargement des besoins';
        this.loading = false;
      }
    });
  }
}
TS

# ------------------------------------------------------------
# 4. DepotComponent complet (2 onglets : Projet / Besoin)
# ------------------------------------------------------------
cat << 'TS' > "$FE/features/depot/depot.component.ts"
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { ProjetService } from '../../core/services/projet.service';
import { BesoinService } from '../../core/services/besoin.service';

@Component({
  selector: 'app-depot',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  template: `
    <div class="mobile-container">
      <h1 class="h4 fw-bold mb-1">Déposer sur FasoRelais</h1>
      <p class="small text-muted mb-3">
        Toute publication est vérifiée par l’administration avant mise en ligne.
      </p>

      <ul class="nav nav-pills mb-3">
        <li class="nav-item">
          <button class="nav-link" [class.active]="onglet === 'projet'" (click)="onglet = 'projet'">
            Projet étudiant (PFE / PFA / Recherche)
          </button>
        </li>
        <li class="nav-item">
          <button class="nav-link" [class.active]="onglet === 'besoin'" (click)="onglet = 'besoin'">
            Besoin du terrain (Structure)
          </button>
        </li>
      </ul>

      <!-- ================= ONGLET PROJET ================= -->
      <div class="card p-4" *ngIf="onglet === 'projet'">
        <div *ngIf="projetSuccess" class="alert alert-success">
          <strong>Projet déposé avec succès.</strong><br />
          Statut : <strong>{{ projetSuccess.statut }}</strong> (en attente de validation par l’administration).
          <div class="mt-2">
            <a routerLink="/catalogue" class="btn btn-sm btn-outline-success">Retour au catalogue</a>
          </div>
        </div>

        <div *ngIf="projetError" class="alert alert-danger">{{ projetError }}</div>

        <form *ngIf="!projetSuccess" (ngSubmit)="submitProjet()">
          <div class="row g-3">
            <div class="col-12">
              <label class="form-label">Titre du projet *</label>
              <input class="form-control" name="titre" [(ngModel)]="projet.titre" required maxlength="200" />
            </div>

            <div class="col-12 col-md-4">
              <label class="form-label">Type *</label>
              <select class="form-select" name="type" [(ngModel)]="projet.type" required>
                <option value="PFE">PFE</option>
                <option value="PFA">PFA</option>
                <option value="RECHERCHE">Recherche</option>
              </select>
            </div>

            <div class="col-6 col-md-4">
              <label class="form-label">Année</label>
              <input type="number" class="form-control" name="annee" [(ngModel)]="projet.annee" min="2000" max="2100" />
            </div>

            <div class="col-6 col-md-4">
              <label class="form-label">Domaine</label>
              <input class="form-control" name="domaine" [(ngModel)]="projet.domaine" placeholder="Agriculture, Santé..." maxlength="120" />
            </div>

            <div class="col-12 col-md-6">
              <label class="form-label">Ville</label>
              <input class="form-control" name="ville" [(ngModel)]="projet.ville" placeholder="Ouagadougou, Koudougou..." maxlength="100" />
            </div>

            <div class="col-12 col-md-6">
              <label class="form-label">Encadrant</label>
              <input class="form-control" name="encadrant" [(ngModel)]="projet.encadrant" maxlength="180" />
            </div>

            <div class="col-12">
              <label class="form-label">Résumé</label>
              <textarea class="form-control" rows="4" name="resume" [(ngModel)]="projet.resume"></textarea>
            </div>

            <div class="col-12 col-md-4">
              <label class="form-label">Nom de l’auteur *</label>
              <input class="form-control" name="auteurNom" [(ngModel)]="projet.auteurNom" required maxlength="180" />
            </div>

            <div class="col-12 col-md-4">
              <label class="form-label">E-mail de contact</label>
              <input type="email" class="form-control" name="auteurEmail" [(ngModel)]="projet.auteurEmail" maxlength="180" />
            </div>

            <div class="col-12 col-md-4">
              <label class="form-label">Téléphone de contact</label>
              <input class="form-control" name="auteurTelephone" [(ngModel)]="projet.auteurTelephone" maxlength="40" />
            </div>

            <div class="col-12">
              <label class="form-label">Fichier PDF * (max 10 Mo)</label>
              <input type="file" class="form-control" accept="application/pdf,.pdf" (change)="onPdfSelected($event)" />
              <div class="small text-muted mt-1" *ngIf="pdfFile">
                Fichier sélectionné : {{ pdfFile.name }} ({{ (pdfFile.size / 1024 / 1024) | number:'1.2-2' }} Mo)
              </div>
            </div>

            <div class="col-12">
              <div class="form-check">
                <input
                  class="form-check-input"
                  type="checkbox"
                  id="consentProjet"
                  name="consentementContact"
                  [(ngModel)]="projet.consentementContact"
                  required
                />
                <label class="form-check-label" for="consentProjet">
                  J’accepte la diffusion du projet et l’affichage de mes coordonnées de contact. *
                </label>
              </div>
            </div>

            <div class="col-12">
              <button class="btn btn-primary w-100" type="submit" [disabled]="projetLoading">
                {{ projetLoading ? 'Envoi en cours...' : 'Déposer le projet' }}
              </button>
            </div>
          </div>
        </form>
      </div>

      <!-- ================= ONGLET BESOIN ================= -->
      <div class="card p-4" *ngIf="onglet === 'besoin'">
        <div *ngIf="besoinSuccess" class="alert alert-success">
          <strong>Besoin enregistré.</strong><br />
          Statut : <strong>{{ besoinSuccess.statut }}</strong><br />
          Code de suivi : <code>{{ besoinSuccess.codeSuivi }}</code>
          <div class="small mt-2">Conservez ce code pour le suivi auprès de l’administration.</div>
          <div class="mt-2">
            <button class="btn btn-sm btn-outline-success" (click)="resetBesoin()">Nouveau besoin</button>
          </div>
        </div>

        <div *ngIf="besoinError" class="alert alert-danger">{{ besoinError }}</div>

        <form *ngIf="!besoinSuccess" (ngSubmit)="submitBesoin()">
          <div class="row g-3">
            <div class="col-12">
              <label class="form-label">Titre du besoin *</label>
              <input class="form-control" name="btitre" [(ngModel)]="besoin.titre" required maxlength="200" />
            </div>

            <div class="col-12">
              <label class="form-label">Description du problème *</label>
              <textarea class="form-control" rows="4" name="bprobleme" [(ngModel)]="besoin.probleme" required></textarea>
            </div>

            <div class="col-12 col-md-6">
              <label class="form-label">Lieu</label>
              <input class="form-control" name="blieu" [(ngModel)]="besoin.lieu" maxlength="150" />
            </div>

            <div class="col-12 col-md-6">
              <label class="form-label">Contraintes (électricité, connexion, budget, langue...)</label>
              <input class="form-control" name="bcontraintes" [(ngModel)]="besoin.contraintes" />
            </div>

            <div class="col-12 col-md-6">
              <label class="form-label">Nom de la structure *</label>
              <input class="form-control" name="structureNom" [(ngModel)]="besoin.structureNom" required maxlength="180" />
            </div>

            <div class="col-12 col-md-6">
              <label class="form-label">Type de structure * (PME, commune, association, coopérative...)</label>
              <input class="form-control" name="structureType" [(ngModel)]="besoin.structureType" required maxlength="60" />
            </div>

            <div class="col-12 col-md-6">
              <label class="form-label">Ville de la structure</label>
              <input class="form-control" name="structureVille" [(ngModel)]="besoin.structureVille" maxlength="100" />
            </div>

            <div class="col-12 col-md-6">
              <label class="form-label">Contact de la structure (téléphone / e-mail)</label>
              <input class="form-control" name="structureContact" [(ngModel)]="besoin.structureContact" maxlength="180" />
            </div>

            <div class="col-12">
              <div class="form-check">
                <input
                  class="form-check-input"
                  type="checkbox"
                  id="consentBesoin"
                  name="consentementAffichageCoordonnees"
                  [(ngModel)]="besoin.consentementAffichageCoordonnees"
                />
                <label class="form-check-label" for="consentBesoin">
                  J’autorise l’affichage public des coordonnées de la structure.
                </label>
              </div>
            </div>

            <div class="col-12">
              <button class="btn btn-primary w-100" type="submit" [disabled]="besoinLoading">
                {{ besoinLoading ? 'Envoi en cours...' : 'Enregistrer le besoin' }}
              </button>
            </div>
          </div>
        </form>
      </div>
    </div>
  `
})
export class DepotComponent {
  onglet: 'projet' | 'besoin' = 'projet';

  // --- Projet ---
  projet = {
    titre: '',
    type: 'PFE',
    resume: '',
    annee: new Date().getFullYear(),
    domaine: '',
    ville: '',
    auteurNom: '',
    auteurEmail: '',
    auteurTelephone: '',
    encadrant: '',
    consentementContact: false
  };
  pdfFile: File | null = null;
  projetLoading = false;
  projetError = '';
  projetSuccess: any = null;

  // --- Besoin ---
  besoin = {
    titre: '',
    probleme: '',
    lieu: '',
    contraintes: '',
    structureNom: '',
    structureType: '',
    structureVille: '',
    structureContact: '',
    consentementAffichageCoordonnees: false
  };
  besoinLoading = false;
  besoinError = '';
  besoinSuccess: any = null;

  constructor(
    private projetService: ProjetService,
    private besoinService: BesoinService
  ) {}

  onPdfSelected(event: Event): void {
    const input = event.target as HTMLInputElement;
    if (input.files && input.files.length > 0) {
      this.pdfFile = input.files[0];
    } else {
      this.pdfFile = null;
    }
  }

  submitProjet(): void {
    this.projetError = '';
    if (!this.projet.consentementContact) {
      this.projetError = 'Vous devez accepter l’accord de diffusion et de contact.';
      return;
    }
    if (!this.pdfFile) {
      this.projetError = 'Le fichier PDF est obligatoire.';
      return;
    }
    if (this.pdfFile.size > 10 * 1024 * 1024) {
      this.projetError = 'Le fichier dépasse la taille maximale autorisée (10 Mo).';
      return;
    }
    if (!this.pdfFile.name.toLowerCase().endsWith('.pdf')) {
      this.projetError = 'Seuls les fichiers .pdf sont acceptés.';
      return;
    }

    const fd = new FormData();
    fd.append('titre', this.projet.titre.trim());
    fd.append('type', this.projet.type);
    if (this.projet.resume) fd.append('resume', this.projet.resume);
    if (this.projet.annee) fd.append('annee', String(this.projet.annee));
    if (this.projet.domaine) fd.append('domaine', this.projet.domaine);
    if (this.projet.ville) fd.append('ville', this.projet.ville);
    fd.append('auteurNom', this.projet.auteurNom.trim());
    if (this.projet.auteurEmail) fd.append('auteurEmail', this.projet.auteurEmail);
    if (this.projet.auteurTelephone) fd.append('auteurTelephone', this.projet.auteurTelephone);
    if (this.projet.encadrant) fd.append('encadrant', this.projet.encadrant);
    fd.append('consentementContact', String(this.projet.consentementContact));
    fd.append('pdf', this.pdfFile, this.pdfFile.name);

    this.projetLoading = true;
    this.projetService.deposer(fd).subscribe({
      next: (res) => {
        this.projetSuccess = res;
        this.projetLoading = false;
      },
      error: (err) => {
        this.projetError = err.message || 'Erreur lors du dépôt du projet';
        this.projetLoading = false;
      }
    });
  }

  submitBesoin(): void {
    this.besoinError = '';
    this.besoinLoading = true;
    this.besoinService.deposer(this.besoin).subscribe({
      next: (res) => {
        this.besoinSuccess = res;
        this.besoinLoading = false;
      },
      error: (err) => {
        this.besoinError = err.message || 'Erreur lors de l’enregistrement du besoin';
        this.besoinLoading = false;
      }
    });
  }

  resetBesoin(): void {
    this.besoinSuccess = null;
    this.besoin = {
      titre: '',
      probleme: '',
      lieu: '',
      contraintes: '',
      structureNom: '',
      structureType: '',
      structureVille: '',
      structureContact: '',
      consentementAffichageCoordonnees: false
    };
  }
}
TS

echo "==> Build Angular de vérification..."
(cd frontend && npm run build)

echo "==> Étape 12 terminée avec succès."
