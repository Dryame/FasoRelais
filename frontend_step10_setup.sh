#!/usr/bin/env bash
set -euo pipefail

echo "==> Étape 10 : Initialisation du Frontend Angular FasoRelais"

if ! command -v node >/dev/null 2>&1 || ! command -v npm >/dev/null 2>&1; then
  echo "ERREUR : Node.js / npm introuvable. Installez Node 18/20 LTS puis relancez."
  exit 1
fi
node -v
npm -v

echo "==> Scaffolding Angular dans frontend/..."
rm -rf frontend
npx --yes @angular/cli@17 new frontend \
  --routing \
  --style=css \
  --standalone \
  --skip-git \
  --defaults

cd frontend
npm install --save bootstrap

echo "==> Configuration de angular.json (Bootstrap + budgets)..."
node - << 'NODE'
const fs = require('fs');
const file = 'angular.json';
const json = JSON.parse(fs.readFileSync(file, 'utf8'));
const project = Object.keys(json.projects)[0];
const build = json.projects[project].architect.build;

build.options.styles = [
  "node_modules/bootstrap/dist/css/bootstrap.min.css",
  "src/styles.css"
];
build.options.scripts = [
  "node_modules/bootstrap/dist/js/bootstrap.bundle.min.js"
];

// Augmenter légèrement les budgets pour éviter un échec de build sur le CSS Bootstrap
if (build.configurations && build.configurations.production && build.configurations.production.budgets) {
  build.configurations.production.budgets = build.configurations.production.budgets.map(b => {
    if (b.type === 'initial') {
      return { ...b, maximumWarning: '1MB', maximumError: '2MB' };
    }
    return b;
  });
}

fs.writeFileSync(file, JSON.stringify(json, null, 2));
console.log("angular.json mis à jour.");
NODE

mkdir -p \
  src/environments \
  src/app/core/models \
  src/app/core/services \
  src/app/core/interceptors \
  src/app/core/guards \
  src/app/shared/pipes \
  src/app/shared/utils \
  src/app/features/accueil \
  src/app/features/informations \
  src/app/features/admin/login \
  src/app/features/catalogue \
  src/app/features/projet-detail \
  src/app/features/besoins \
  src/app/features/depot/depot-projet \
  src/app/features/depot/depot-besoin \
  src/app/features/admin/dashboard \
  src/app/features/admin/file-attente

# ------------------------------------------------------------
# Environments
# ------------------------------------------------------------
cat << 'TS' > src/environments/environment.ts
export const environment = {
  production: false,
  apiUrl: 'http://localhost:8080/api'
};
TS

cat << 'TS' > src/environments/environment.prod.ts
export const environment = {
  production: true,
  apiUrl: '/api'
};
TS

# ------------------------------------------------------------
# Styles globaux mobile-first
# ------------------------------------------------------------
cat << 'CSS' > src/styles.css
@import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap');

body {
  font-family: 'Inter', system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
  background-color: #f6f7f9;
  color: #1f2937;
}

.navbar-brand {
  font-weight: 700;
  letter-spacing: -0.02em;
}

.mobile-container {
  max-width: 960px;
  margin: 0 auto;
  padding: 1rem;
}

.card {
  border: none;
  border-radius: 0.75rem;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.05);
}

.hero-card {
  background: linear-gradient(135deg, #0d6efd 0%, #0a58ca 100%);
  color: #fff;
  border-radius: 1rem;
}

.badge-soft-primary {
  background-color: #e7f1ff;
  color: #0d6efd;
}

.badge-soft-success {
  background-color: #e6f4ea;
  color: #198754;
}

.text-truncate-3 {
  display: -webkit-box;
  -webkit-line-clamp: 3;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.cursor-pointer {
  cursor: pointer;
}
CSS

# ------------------------------------------------------------
# Modèles TypeScript
# ------------------------------------------------------------
cat << 'TS' > src/app/core/models/api.model.ts
export interface PageResponse<T> {
  content: T[];
  page: number;
  size: number;
  totalElements: number;
  totalPages: number;
}

export interface ApiError {
  code: string;
  message: string;
  details?: Record<string, string>;
  timestamp?: string;
}
TS

cat << 'TS' > src/app/core/models/projet.model.ts
export interface Projet {
  id: number;
  titre: string;
  type: 'PFE' | 'PFA' | 'RECHERCHE' | string;
  resume?: string | null;
  annee?: number | null;
  domaine?: string | null;
  ville?: string | null;
  taillePdf?: number | null;
  pdfDisponible: boolean;
  pdfUrl?: string | null;
  statut: string;
  auteurNom: string;
  encadrant?: string | null;
  contactEmail?: string | null;
  contactTelephone?: string | null;
  dateCreation?: string | null;
  datePublication?: string | null;
}
TS

cat << 'TS' > src/app/core/models/besoin.model.ts
export interface Besoin {
  id: number;
  titre: string;
  probleme: string;
  lieu?: string | null;
  contraintes?: string | null;
  statut: string;
  codeSuivi?: string | null;
  structureNom?: string | null;
  structureType?: string | null;
  structureVille?: string | null;
  structureContact?: string | null;
  consentementAffichageCoordonnees: boolean;
  dateCreation?: string | null;
  dateVerification?: string | null;
}
TS

cat << 'TS' > src/app/core/models/accueil.model.ts
import { Projet } from './projet.model';
import { Besoin } from './besoin.model';

export interface AccueilResponse {
  projetsPublies: number;
  besoinsOuverts: number;
  derniersProjets: Projet[];
  besoinsRecents: Besoin[];
}
TS

cat << 'TS' > src/app/core/models/auth.model.ts
export interface LoginRequest {
  email: string;
  password: string;
}

export interface LoginResponse {
  token: string;
  email: string;
  role: string;
}
TS

# ------------------------------------------------------------
# Shared : pipe taille fichier + util WhatsApp
# ------------------------------------------------------------
cat << 'TS' > src/app/shared/pipes/file-size.pipe.ts
import { Pipe, PipeTransform } from '@angular/core';

@Pipe({ name: 'fileSize', standalone: true })
export class FileSizePipe implements PipeTransform {
  transform(bytes?: number | null): string {
    if (bytes === null || bytes === undefined) return '';
    if (bytes < 1024) return `${bytes} o`;
    if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} Ko`;
    return `${(bytes / (1024 * 1024)).toFixed(2)} Mo`;
  }
}
TS

cat << 'TS' > src/app/shared/utils/whatsapp.util.ts
export class WhatsappUtil {
  static share(text: string, url?: string): void {
    const full = url ? `${text} ${url}` : text;
    const link = `https://wa.me/?text=${encodeURIComponent(full)}`;
    window.open(link, '_blank', 'noopener');
  }
}
TS

# ------------------------------------------------------------
# Core Services
# ------------------------------------------------------------
cat << 'TS' > src/app/core/services/auth.service.ts
import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { BehaviorSubject, Observable, tap } from 'rxjs';
import { environment } from '../../../environments/environment';
import { LoginRequest, LoginResponse } from '../models/auth.model';

@Injectable({ providedIn: 'root' })
export class AuthService {
  private readonly tokenKey = 'fasorelais_token';
  private readonly emailKey = 'fasorelais_email';
  private readonly roleKey = 'fasorelais_role';

  private loggedIn$ = new BehaviorSubject<boolean>(this.hasToken());

  constructor(private http: HttpClient) {}

  login(payload: LoginRequest): Observable<LoginResponse> {
    return this.http.post<LoginResponse>(`${environment.apiUrl}/auth/login`, payload).pipe(
      tap((res) => {
        localStorage.setItem(this.tokenKey, res.token);
        localStorage.setItem(this.emailKey, res.email);
        localStorage.setItem(this.roleKey, res.role);
        this.loggedIn$.next(true);
      })
    );
  }

  logout(): void {
    localStorage.removeItem(this.tokenKey);
    localStorage.removeItem(this.emailKey);
    localStorage.removeItem(this.roleKey);
    this.loggedIn$.next(false);
  }

  getToken(): string | null {
    return localStorage.getItem(this.tokenKey);
  }

  getEmail(): string | null {
    return localStorage.getItem(this.emailKey);
  }

  isLoggedIn(): boolean {
    return this.hasToken();
  }

  isAdmin(): boolean {
    return localStorage.getItem(this.roleKey) === 'ADMIN';
  }

  private hasToken(): boolean {
    return !!localStorage.getItem(this.tokenKey);
  }
}
TS

cat << 'TS' > src/app/core/services/accueil.service.ts
import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { AccueilResponse } from '../models/accueil.model';

@Injectable({ providedIn: 'root' })
export class AccueilService {
  constructor(private http: HttpClient) {}

  charger(): Observable<AccueilResponse> {
    return this.http.get<AccueilResponse>(`${environment.apiUrl}/accueil`);
  }
}
TS

cat << 'TS' > src/app/core/services/projet.service.ts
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

  pdfUrl(id: number): string {
    return `${environment.apiUrl}/projets/${id}/pdf`;
  }
}
TS

cat << 'TS' > src/app/core/services/besoin.service.ts
import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { PageResponse } from '../models/api.model';
import { Besoin } from '../models/besoin.model';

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
}
TS

cat << 'TS' > src/app/core/services/information.service.ts
import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';

export interface FaqItem {
  q: string;
  r: string;
}

@Injectable({ providedIn: 'root' })
export class InformationService {
  constructor(private http: HttpClient) {}

  getFaq(): Observable<FaqItem[]> {
    return this.http.get<FaqItem[]>(`${environment.apiUrl}/informations/faq`);
  }
}
TS

# ------------------------------------------------------------
# Interceptors & Guard
# ------------------------------------------------------------
cat << 'TS' > src/app/core/interceptors/auth.interceptor.ts
import { HttpInterceptorFn } from '@angular/common/http';
import { inject } from '@angular/core';
import { AuthService } from '../services/auth.service';

export const authInterceptor: HttpInterceptorFn = (req, next) => {
  const auth = inject(AuthService);
  const token = auth.getToken();
  if (token) {
    return next(req.clone({
      setHeaders: { Authorization: `Bearer ${token}` }
    }));
  }
  return next(req);
};
TS

cat << 'TS' > src/app/core/interceptors/error.interceptor.ts
import { HttpInterceptorFn } from '@angular/common/http';
import { catchError, throwError } from 'rxjs';

export const errorInterceptor: HttpInterceptorFn = (req, next) => {
  return next(req).pipe(
    catchError((err) => {
      const apiMessage =
        err?.error?.message ||
        (err?.error?.details ? Object.values(err.error.details).join(', ') : null) ||
        err?.message ||
        'Une erreur est survenue';
      return throwError(() => new Error(String(apiMessage)));
    })
  );
};
TS

cat << 'TS' > src/app/core/guards/admin.guard.ts
import { CanActivateFn, Router } from '@angular/router';
import { inject } from '@angular/core';
import { AuthService } from '../services/auth.service';

export const adminGuard: CanActivateFn = () => {
  const auth = inject(AuthService);
  const router = inject(Router);
  if (auth.isLoggedIn() && auth.isAdmin()) {
    return true;
  }
  router.navigate(['/admin/login']);
  return false;
};
TS

# ------------------------------------------------------------
# Feature Accueil
# ------------------------------------------------------------
cat << 'TS' > src/app/features/accueil/accueil.component.ts
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { AccueilService } from '../../core/services/accueil.service';
import { AccueilResponse } from '../../core/models/accueil.model';
import { FileSizePipe } from '../../shared/pipes/file-size.pipe';
import { WhatsappUtil } from '../../shared/utils/whatsapp.util';

@Component({
  selector: 'app-accueil',
  standalone: true,
  imports: [CommonModule, RouterLink, FileSizePipe],
  template: `
    <div class="mobile-container">
      <div class="hero-card p-4 p-md-5 mb-4">
        <span class="badge bg-light text-primary mb-2">Burkina Faso</span>
        <h1 class="h2 fw-bold mb-2">FasoRelais</h1>
        <p class="mb-3 opacity-75">
          Un besoin réel, un projet étudiant, une solution utile.
        </p>
        <div class="d-flex flex-wrap gap-2">
          <a routerLink="/catalogue" class="btn btn-light fw-semibold">Explorer le catalogue</a>
          <a routerLink="/depot" class="btn btn-outline-light">Déposer un projet / besoin</a>
        </div>
      </div>

      <div *ngIf="loading" class="alert alert-light border text-center">
        Chargement des données...
      </div>
      <div *ngIf="error" class="alert alert-danger">{{ error }}</div>

      <ng-container *ngIf="data">
        <div class="row g-3 mb-4">
          <div class="col-6 col-md-3">
            <div class="card p-3 text-center h-100">
              <div class="fs-2 fw-bold text-primary">{{ data.projetsPublies }}</div>
              <div class="small text-muted">Projets publiés</div>
            </div>
          </div>
          <div class="col-6 col-md-3">
            <div class="card p-3 text-center h-100">
              <div class="fs-2 fw-bold text-success">{{ data.besoinsOuverts }}</div>
              <div class="small text-muted">Besoins ouverts</div>
            </div>
          </div>
        </div>

        <div class="d-flex justify-content-between align-items-center mb-2">
          <h2 class="h5 fw-bold mb-0">Dernières publications</h2>
          <a routerLink="/catalogue" class="small text-decoration-none">Tout voir</a>
        </div>

        <div *ngIf="data.derniersProjets.length === 0" class="card p-4 text-center text-muted mb-4">
          Aucun projet publié pour le moment.
        </div>

        <div class="row g-3 mb-4">
          <div class="col-12 col-md-6" *ngFor="let p of data.derniersProjets">
            <div class="card p-3 h-100 d-flex flex-column">
              <div class="d-flex justify-content-between align-items-start mb-2">
                <span class="badge badge-soft-primary">{{ p.type }}</span>
                <span class="small text-muted" *ngIf="p.annee">{{ p.annee }}</span>
              </div>
              <h3 class="h6 fw-bold mb-1">{{ p.titre }}</h3>
              <div class="small text-muted mb-2">
                {{ p.auteurNom }}<span *ngIf="p.encadrant"> · Encadrant : {{ p.encadrant }}</span>
              </div>
              <p class="small text-secondary text-truncate-3 mb-3">{{ p.resume }}</p>
              <div class="mt-auto d-flex flex-wrap gap-2 align-items-center">
                <a [routerLink]="['/projets', p.id]" class="btn btn-sm btn-primary">Voir la fiche</a>
                <button type="button" class="btn btn-sm btn-outline-success" (click)="partager(p.titre, p.id)">
                  WhatsApp
                </button>
                <span class="small text-muted ms-auto" *ngIf="p.taillePdf">
                  {{ p.taillePdf | fileSize }}
                </span>
              </div>
            </div>
          </div>
        </div>

        <div class="d-flex justify-content-between align-items-center mb-2">
          <h2 class="h5 fw-bold mb-0">Besoins récents du terrain</h2>
          <a routerLink="/besoins" class="small text-decoration-none">Tout voir</a>
        </div>

        <div *ngIf="data.besoinsRecents.length === 0" class="card p-4 text-center text-muted">
          Aucun besoin ouvert pour le moment.
        </div>

        <div class="row g-3">
          <div class="col-12 col-md-6" *ngFor="let b of data.besoinsRecents">
            <div class="card p-3 h-100">
              <div class="d-flex justify-content-between align-items-start mb-1">
                <span class="badge badge-soft-success">Besoin ouvert</span>
                <span class="small text-muted" *ngIf="b.lieu">{{ b.lieu }}</span>
              </div>
              <h3 class="h6 fw-bold mb-1">{{ b.titre }}</h3>
              <div class="small text-muted mb-2" *ngIf="b.structureNom">
                {{ b.structureNom }} <span *ngIf="b.structureType">({{ b.structureType }})</span>
              </div>
              <p class="small text-secondary text-truncate-3 mb-2">{{ b.probleme }}</p>
              <div class="mt-auto">
                <a [routerLink]="['/besoins', b.id]" class="btn btn-sm btn-outline-primary">Détails du besoin</a>
              </div>
            </div>
          </div>
        </div>
      </ng-container>
    </div>
  `
})
export class AccueilComponent implements OnInit {
  data?: AccueilResponse;
  loading = true;
  error = '';

  constructor(private accueilService: AccueilService) {}

  ngOnInit(): void {
    this.accueilService.charger().subscribe({
      next: (res) => {
        this.data = res;
        this.loading = false;
      },
      error: (err) => {
        this.error = err.message || 'Erreur lors du chargement de l’accueil';
        this.loading = false;
      }
    });
  }

  partager(titre: string, id: number): void {
    const url = `${window.location.origin}/projets/${id}`;
    WhatsappUtil.share(`Projet FasoRelais : ${titre}`, url);
  }
}
TS

# ------------------------------------------------------------
# Feature Informations
# ------------------------------------------------------------
cat << 'TS' > src/app/features/informations/informations.component.ts
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { InformationService, FaqItem } from '../../core/services/information.service';

@Component({
  selector: 'app-informations',
  standalone: true,
  imports: [CommonModule],
  template: `
    <div class="mobile-container">
      <div class="card p-4 mb-4">
        <h1 class="h4 fw-bold mb-2">À propos de FasoRelais</h1>
        <p class="text-secondary mb-0">
          FasoRelais est une plateforme de publication et de consultation des projets
          PFE, PFA et de recherche au Burkina Faso. Elle relie les étudiants aux besoins
          réels du terrain (PME, communes, associations, coopératives, centres de santé).
        </p>
      </div>

      <div class="card p-4 mb-4">
        <h2 class="h5 fw-bold mb-3">Règles de confiance</h2>
        <ul class="mb-0 text-secondary">
          <li>Aucune publication sans validation par l’administration.</li>
          <li>Auteur toujours cité.</li>
          <li>Coordonnées affichées uniquement avec l’accord de la structure ou de l’étudiant.</li>
          <li>Seuls les fichiers PDF sont acceptés et contrôlés.</li>
        </ul>
      </div>

      <div class="card p-4 mb-4">
        <h2 class="h5 fw-bold mb-3">FAQ</h2>
        <div *ngIf="faqError" class="alert alert-warning py-2">{{ faqError }}</div>
        <div class="accordion" id="faqAccordion" *ngIf="faq.length > 0">
          <div class="accordion-item" *ngFor="let item of faq; let i = index">
            <h2 class="accordion-header">
              <button class="accordion-button collapsed" type="button"
                      data-bs-toggle="collapse"
                      [attr.data-bs-target]="'#faq-' + i">
                {{ item.q }}
              </button>
            </h2>
            <div [id]="'faq-' + i" class="accordion-collapse collapse" data-bs-parent="#faqAccordion">
              <div class="accordion-body text-secondary">{{ item.r }}</div>
            </div>
          </div>
        </div>
      </div>

      <div class="card p-4">
        <h2 class="h5 fw-bold mb-2">Contact</h2>
        <p class="text-secondary mb-1">Pour toute question ou proposition de besoin terrain :</p>
        <p class="mb-0 fw-semibold">contact&#64;fasorelais.bf</p>
      </div>
    </div>
  `
})
export class InformationsComponent implements OnInit {
  faq: FaqItem[] = [];
  faqError = '';

  constructor(private infoService: InformationService) {}

  ngOnInit(): void {
    this.infoService.getFaq().subscribe({
      next: (items) => (this.faq = items),
      error: (err) => (this.faqError = err.message || 'FAQ indisponible')
    });
  }
}
TS

# ------------------------------------------------------------
# Feature Admin Login
# ------------------------------------------------------------
cat << 'TS' > src/app/features/admin/login/login.component.ts
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { Router } from '@angular/router';
import { AuthService } from '../../../core/services/auth.service';

@Component({
  selector: 'app-admin-login',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule],
  template: `
    <div class="mobile-container">
      <div class="card p-4 mx-auto" style="max-width: 420px;">
        <h1 class="h4 fw-bold mb-3">Connexion administration</h1>
        <form [formGroup]="form" (ngSubmit)="submit()">
          <div class="mb-3">
            <label class="form-label">E-mail administrateur</label>
            <input type="email" class="form-control" formControlName="email" autocomplete="username" />
          </div>
          <div class="mb-3">
            <label class="form-label">Mot de passe</label>
            <input type="password" class="form-control" formControlName="password" autocomplete="current-password" />
          </div>
          <div *ngIf="error" class="alert alert-danger py-2 small">{{ error }}</div>
          <button class="btn btn-primary w-100" [disabled]="form.invalid || loading">
            {{ loading ? 'Connexion...' : 'Se connecter' }}
          </button>
        </form>
      </div>
    </div>
  `
})
export class AdminLoginComponent {
  form = this.fb.group({
    email: ['', [Validators.required, Validators.email]],
    password: ['', Validators.required]
  });
  loading = false;
  error = '';

  constructor(private fb: FormBuilder, private auth: AuthService, private router: Router) {}

  submit(): void {
    if (this.form.invalid) return;
    this.loading = true;
    this.error = '';
    this.auth.login(this.form.getRawValue() as any).subscribe({
      next: () => {
        this.loading = false;
        this.router.navigate(['/admin']);
      },
      error: (err) => {
        this.error = err.message || 'Identifiants invalides';
        this.loading = false;
      }
    });
  }
}
TS

# ------------------------------------------------------------
# App Shell, Routes, Config
# ------------------------------------------------------------
cat << 'TS' > src/app/app.routes.ts
import { Routes } from '@angular/router';
import { AccueilComponent } from './features/accueil/accueil.component';
import { InformationsComponent } from './features/informations/informations.component';
import { AdminLoginComponent } from './features/admin/login/login.component';
import { adminGuard } from './core/guards/admin.guard';

export const routes: Routes = [
  { path: '', component: AccueilComponent },
  { path: 'informations', component: InformationsComponent },
  { path: 'admin/login', component: AdminLoginComponent },
  { path: 'catalogue', loadComponent: () => import('./features/catalogue/catalogue.component').then(m => m.CatalogueComponent).catch(() => AccueilComponent) },
  { path: 'besoins', loadComponent: () => import('./features/besoins/besoins.component').then(m => m.BesoinsComponent).catch(() => AccueilComponent) },
  { path: 'depot', loadComponent: () => import('./features/depot/depot.component').then(m => m.DepotComponent).catch(() => AccueilComponent) },
  { path: 'admin', canActivate: [adminGuard], loadComponent: () => import('./features/admin/dashboard/dashboard.component').then(m => m.AdminDashboardComponent).catch(() => AccueilComponent) },
  { path: '**', redirectTo: '' }
];
TS

cat << 'TS' > src/app/app.config.ts
import { ApplicationConfig, provideZoneChangeDetection } from '@angular/core';
import { provideRouter } from '@angular/router';
import { provideHttpClient, withInterceptors } from '@angular/common/http';
import { routes } from './app.routes';
import { authInterceptor } from './core/interceptors/auth.interceptor';
import { errorInterceptor } from './core/interceptors/error.interceptor';

export const appConfig: ApplicationConfig = {
  providers: [
    provideZoneChangeDetection({ eventCoalescing: true }),
    provideRouter(routes),
    provideHttpClient(withInterceptors([authInterceptor, errorInterceptor]))
  ]
};
TS

cat << 'TS' > src/app/app.component.ts
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { AuthService } from './core/services/auth.service';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [CommonModule, RouterOutlet, RouterLink, RouterLinkActive],
  template: `
    <nav class="navbar navbar-expand-lg navbar-light bg-white border-bottom sticky-top">
      <div class="container">
        <a class="navbar-brand text-primary" routerLink="/">FasoRelais</a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav">
          <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="mainNav">
          <ul class="navbar-nav me-auto mb-2 mb-lg-0">
            <li class="nav-item"><a class="nav-link" routerLink="/catalogue" routerLinkActive="active">Catalogue</a></li>
            <li class="nav-item"><a class="nav-link" routerLink="/besoins" routerLinkActive="active">Besoins</a></li>
            <li class="nav-item"><a class="nav-link" routerLink="/depot" routerLinkActive="active">Déposer</a></li>
            <li class="nav-item"><a class="nav-link" routerLink="/informations" routerLinkActive="active">Infos</a></li>
          </ul>
          <div class="d-flex gap-2 align-items-center">
            <ng-container *ngIf="!auth.isLoggedIn()">
              <a class="btn btn-sm btn-outline-secondary" routerLink="/admin/login">Admin</a>
            </ng-container>
            <ng-container *ngIf="auth.isLoggedIn()">
              <a class="btn btn-sm btn-outline-primary" routerLink="/admin">Tableau de bord</a>
              <button class="btn btn-sm btn-outline-danger" (click)="logout()">Déconnexion</button>
            </ng-container>
          </div>
        </div>
      </div>
    </nav>

    <main class="pb-5">
      <router-outlet />
    </main>

    <footer class="border-top bg-white py-3 mt-auto">
      <div class="container text-center small text-muted">
        FasoRelais — Plateforme des projets PFE, PFA et recherche au Burkina Faso
      </div>
    </footer>
  `
})
export class AppComponent {
  constructor(public auth: AuthService, private router: Router) {}

  logout(): void {
    this.auth.logout();
    this.router.navigate(['/']);
  }
}
TS

# Nettoyage des .gitkeep éventuels
find src/app -name ".gitkeep" -delete

echo "==> Build de vérification Angular..."
npm run build

cd ..
echo "==> Étape 10 terminée : Frontend Angular initialisé, Accueil + Infos + Login Admin prêts."
