#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
FE="frontend/src/app"
mkdir -p "$FE"/{core/models,core/services,core/interceptors,core/guards,shared/pipes,shared/utils,features/accueil,features/catalogue,features/projet-detail,features/besoins,features/depot,features/admin/login,features/admin/dashboard,features/informations}

echo "==> 1. Injection Bootstrap Icons + titre + langue dans frontend/src/index.html"
cat << 'HTML' > frontend/src/index.html
<!doctype html>
<html lang="fr">
<head>
  <meta charset="utf-8">
  <title>FasoRelais — Projets PFE, PFA et besoins du terrain</title>
  <base href="/">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
</head>
<body>
  <app-root></app-root>
</body>
</html>
HTML

echo "==> 2. Design System global (frontend/src/styles.css)"
cat << 'CSS' > frontend/src/styles.css
:root {
  --fr-primary: #0f3d3e;
  --fr-primary-600: #145252;
  --fr-accent: #0d9488;
  --fr-accent-soft: #ccfbf1;
  --fr-gold: #d97706;
  --fr-bg: #f4f6f8;
  --fr-surface: #ffffff;
  --fr-border: #e2e8f0;
  --fr-text: #0f172a;
  --fr-muted: #64748b;
  --fr-radius: 14px;
  --fr-shadow: 0 4px 20px rgba(15, 23, 42, 0.06);
}

* { box-sizing: border-box; }

body {
  font-family: 'Inter', system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
  background-color: var(--fr-bg);
  color: var(--fr-text);
  margin: 0;
  min-height: 100vh;
  display: flex;
  flex-direction: column;
}

app-root {
  display: flex;
  flex-direction: column;
  min-height: 100vh;
}

main { flex: 1; }

.page-wrap {
  max-width: 1160px;
  margin: 0 auto;
  padding: 1.5rem 1rem 3rem;
}

/* Navbar */
.fr-navbar {
  background: #ffffff;
  border-bottom: 1px solid var(--fr-border);
  position: sticky;
  top: 0;
  z-index: 1030;
}

.fr-brand {
  display: inline-flex;
  align-items: center;
  gap: 0.6rem;
  font-weight: 800;
  font-size: 1.2rem;
  color: var(--fr-primary);
  text-decoration: none;
  letter-spacing: -0.02em;
}

.fr-brand-mark {
  width: 36px;
  height: 36px;
  border-radius: 10px;
  background: linear-gradient(135deg, var(--fr-primary), var(--fr-accent));
  color: #fff;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-size: 1.1rem;
}

.fr-nav-link {
  color: #334155;
  font-weight: 500;
  font-size: 0.95rem;
  padding: 0.45rem 0.75rem;
  border-radius: 8px;
  text-decoration: none;
  transition: all 0.15s ease;
}
.fr-nav-link:hover, .fr-nav-link.active {
  color: var(--fr-primary);
  background: #f0fdfa;
}

/* Cards & surfaces */
.fr-card {
  background: var(--fr-surface);
  border: 1px solid var(--fr-border);
  border-radius: var(--fr-radius);
  box-shadow: var(--fr-shadow);
}

.fr-card-hover {
  transition: transform 0.18s ease, box-shadow 0.18s ease;
}
.fr-card-hover:hover {
  transform: translateY(-2px);
  box-shadow: 0 10px 28px rgba(15, 23, 42, 0.09);
}

/* Hero */
.fr-hero {
  background: radial-gradient(circle at top right, #115e59 0%, #0f3d3e 55%, #082627 100%);
  color: #fff;
  border-radius: 20px;
  padding: 2.25rem 1.5rem;
  box-shadow: 0 12px 32px rgba(15, 61, 62, 0.25);
}

.fr-hero-search {
  background: #fff;
  border-radius: 12px;
  padding: 0.35rem;
  display: flex;
  gap: 0.35rem;
  box-shadow: 0 8px 24px rgba(0,0,0,0.12);
}
.fr-hero-search input {
  border: 0;
  box-shadow: none !important;
  font-size: 0.95rem;
}

/* Badges */
.fr-badge {
  display: inline-flex;
  align-items: center;
  gap: 0.3rem;
  font-size: 0.75rem;
  font-weight: 600;
  padding: 0.25rem 0.6rem;
  border-radius: 999px;
  letter-spacing: 0.01em;
}
.fr-badge-primary { background: #e0f2fe; color: #0369a1; }
.fr-badge-success { background: #dcfce7; color: #15803d; }
.fr-badge-warning { background: #fef3c7; color: #b45309; }
.fr-badge-neutral { background: #f1f5f9; color: #334155; }
.fr-badge-danger  { background: #fee2e2; color: #b91c1c; }

/* KPI */
.fr-kpi-icon {
  width: 44px;
  height: 44px;
  border-radius: 12px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-size: 1.25rem;
}

/* Section heading */
.fr-section-title {
  font-weight: 800;
  letter-spacing: -0.02em;
  color: var(--fr-text);
}

/* Forms */
.form-label {
  font-weight: 600;
  font-size: 0.88rem;
  color: #1e293b;
  margin-bottom: 0.35rem;
}
.form-control, .form-select {
  border-radius: 10px;
  border-color: #cbd5e1;
  padding: 0.6rem 0.85rem;
  font-size: 0.95rem;
}
.form-control:focus, .form-select:focus {
  border-color: var(--fr-accent);
  box-shadow: 0 0 0 3px rgba(13, 148, 136, 0.15);
}

.fr-section-badge {
  width: 28px;
  height: 28px;
  border-radius: 8px;
  background: var(--fr-primary);
  color: #fff;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-weight: 700;
  font-size: 0.85rem;
  flex-shrink: 0;
}

.fr-upload-box {
  border: 2px dashed #94a3b8;
  border-radius: 12px;
  padding: 1.25rem;
  text-align: center;
  background: #f8fafc;
  transition: border-color 0.15s ease, background 0.15s ease;
}
.fr-upload-box:hover {
  border-color: var(--fr-accent);
  background: #f0fdfa;
}

/* Tabs */
.fr-pills .nav-link {
  border-radius: 10px;
  font-weight: 600;
  font-size: 0.92rem;
  color: #475569;
  padding: 0.65rem 1.1rem;
}
.fr-pills .nav-link.active {
  background: var(--fr-primary) !important;
  color: #fff !important;
}

/* Footer */
.fr-footer {
  background: #0b292a;
  color: #cbd5e1;
  margin-top: auto;
}
.fr-footer a {
  color: #94a3b8;
  text-decoration: none;
  font-size: 0.9rem;
}
.fr-footer a:hover { color: #fff; }
.fr-footer h6 {
  color: #fff;
  font-weight: 700;
  font-size: 0.9rem;
  text-transform: uppercase;
  letter-spacing: 0.05em;
  margin-bottom: 0.85rem;
}

.text-clamp-3 {
  display: -webkit-box;
  -webkit-line-clamp: 3;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.text-clamp-4 {
  display: -webkit-box;
  -webkit-line-clamp: 4;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.fr-meta-box {
  background: #f8fafc;
  border: 1px solid #e2e8f0;
  border-radius: 10px;
  padding: 0.65rem 0.8rem;
  font-size: 0.85rem;
}
CSS

echo "==> 3. App Shell : Navbar professionnelle + Footer complet"
cat << 'TS' > "$FE/app.component.ts"
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { AuthService } from './core/services/auth.service';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [CommonModule, RouterOutlet, RouterLink, RouterLinkActive],
  template: `
    <nav class="fr-navbar py-2">
      <div class="container d-flex align-items-center justify-content-between">
        <a class="fr-brand" routerLink="/">
          <span class="fr-brand-mark"><i class="bi bi-diagram-3-fill"></i></span>
          <span>FasoRelais</span>
        </a>

        <div class="d-none d-lg-flex align-items-center gap-1">
          <a class="fr-nav-link" routerLink="/catalogue" routerLinkActive="active">Catalogue</a>
          <a class="fr-nav-link" routerLink="/besoins" routerLinkActive="active">Besoins du terrain</a>
          <a class="fr-nav-link" routerLink="/depot" routerLinkActive="active">Déposer</a>
          <a class="fr-nav-link" routerLink="/informations" routerLinkActive="active">À propos</a>
        </div>

        <div class="d-flex align-items-center gap-2">
          <ng-container *ngIf="!auth.isLoggedIn()">
            <a class="btn btn-sm btn-outline-secondary" routerLink="/admin/login">
              <i class="bi bi-shield-lock me-1"></i>Admin
            </a>
            <a class="btn btn-sm btn-primary d-none d-sm-inline-flex" routerLink="/depot">
              <i class="bi bi-plus-lg me-1"></i>Déposer
            </a>
          </ng-container>
          <ng-container *ngIf="auth.isLoggedIn()">
            <a class="btn btn-sm btn-outline-primary" routerLink="/admin">
              <i class="bi bi-speedometer2 me-1"></i>Administration
            </a>
            <button class="btn btn-sm btn-outline-danger" (click)="logout()">
              <i class="bi bi-box-arrow-right"></i>
            </button>
          </ng-container>
        </div>
      </div>

      <!-- Navigation mobile -->
      <div class="container d-lg-none pt-2 pb-1 border-top mt-2">
        <div class="d-flex justify-content-around">
          <a class="fr-nav-link small" routerLink="/catalogue" routerLinkActive="active">
            <i class="bi bi-grid me-1"></i>Catalogue
          </a>
          <a class="fr-nav-link small" routerLink="/besoins" routerLinkActive="active">
            <i class="bi bi-briefcase me-1"></i>Besoins
          </a>
          <a class="fr-nav-link small" routerLink="/depot" routerLinkActive="active">
            <i class="bi bi-cloud-arrow-up me-1"></i>Déposer
          </a>
          <a class="fr-nav-link small" routerLink="/informations" routerLinkActive="active">
            <i class="bi bi-info-circle me-1"></i>Infos
          </a>
        </div>
      </div>
    </nav>

    <main>
      <router-outlet />
    </main>

    <!-- Pied de page professionnel -->
    <footer class="fr-footer pt-5 pb-4">
      <div class="container">
        <div class="row g-4">
          <div class="col-12 col-lg-4">
            <div class="fr-brand text-white mb-2">
              <span class="fr-brand-mark"><i class="bi bi-diagram-3-fill"></i></span>
              <span>FasoRelais</span>
            </div>
            <p class="small text-secondary mb-3" style="line-height: 1.6;">
              Plateforme burkinabè de publication des projets PFE, PFA et de recherche.
              Elle connecte les étudiants aux besoins réels des PME, communes,
              coopératives, associations et centres de santé.
            </p>
            <div class="d-flex gap-2">
              <span class="fr-badge fr-badge-neutral"><i class="bi bi-shield-check"></i> Validation humaine</span>
              <span class="fr-badge fr-badge-neutral"><i class="bi bi-phone"></i> Mobile-first</span>
            </div>
          </div>

          <div class="col-6 col-md-3 col-lg-2">
            <h6>Plateforme</h6>
            <ul class="list-unstyled d-grid gap-2 mb-0">
              <li><a routerLink="/catalogue">Catalogue PFE / PFA</a></li>
              <li><a routerLink="/besoins">Besoins ouverts</a></li>
              <li><a routerLink="/depot">Déposer un projet</a></li>
              <li><a routerLink="/depot">Proposer un besoin</a></li>
            </ul>
          </div>

          <div class="col-6 col-md-3 col-lg-3">
            <h6>Institution & Terrain</h6>
            <ul class="list-unstyled d-grid gap-2 mb-0">
              <li><a routerLink="/besoins">Projets tutorés EPO</a></li>
              <li><a routerLink="/informations">Règles de confiance</a></li>
              <li><a routerLink="/informations">FAQ étudiants</a></li>
              <li><a routerLink="/admin/login">Espace administrateur</a></li>
            </ul>
          </div>

          <div class="col-12 col-md-6 col-lg-3">
            <h6>Contact & Conformité</h6>
            <ul class="list-unstyled d-grid gap-2 mb-0">
              <li><i class="bi bi-geo-alt me-2"></i>Ouagadougou, Burkina Faso</li>
              <li><i class="bi bi-envelope me-2"></i>contact&#64;fasorelais.bf</li>
              <li><i class="bi bi-journal-check me-2"></i>Données personnelles : CIL Burkina Faso</li>
              <li><i class="bi bi-c-circle me-2"></i>{{ annee }} FasoRelais — Projet académique</li>
            </ul>
          </div>
        </div>

        <hr class="border-secondary my-4 opacity-25">

        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 small text-secondary">
          <span>Aucune publication sans validation de l’administration et accord de l’auteur.</span>
          <span>Version MVP 1.0 — Génie Informatique / EPO</span>
        </div>
      </div>
    </footer>
  `
})
export class AppComponent {
  annee = new Date().getFullYear();

  constructor(public auth: AuthService, private router: Router) {}

  logout(): void {
    this.auth.logout();
    this.router.navigate(['/']);
  }
}
TS

echo "==> 4. Page Accueil professionnelle"
cat << 'TS' > "$FE/features/accueil/accueil.component.ts"
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router, RouterLink } from '@angular/router';
import { AccueilService } from '../../core/services/accueil.service';
import { AccueilResponse } from '../../core/models/accueil.model';
import { FileSizePipe } from '../../shared/pipes/file-size.pipe';
import { WhatsappUtil } from '../../shared/utils/whatsapp.util';

@Component({
  selector: 'app-accueil',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink, FileSizePipe],
  template: `
    <div class="page-wrap">
      <!-- HERO -->
      <section class="fr-hero mb-4">
        <div class="row align-items-center g-4">
          <div class="col-12 col-lg-8">
            <span class="fr-badge mb-2" style="background: rgba(255,255,255,0.16); color:#fff;">
              <i class="bi bi-geo-alt-fill"></i> Plateforme nationale — Burkina Faso
            </span>
            <h1 class="fw-bold mb-2" style="font-size: clamp(1.6rem, 3vw, 2.3rem);">
              Un besoin réel, un projet étudiant, une solution utile.
            </h1>
            <p class="mb-0 opacity-75" style="max-width: 620px;">
              Consultez les projets PFE, PFA et de recherche validés, découvrez les besoins
              du terrain et déposez vos travaux en toute confiance.
            </p>
          </div>
          <div class="col-12 col-lg-4">
            <form class="fr-hero-search" (ngSubmit)="rechercher()">
              <input
                type="text"
                class="form-control"
                name="q"
                [(ngModel)]="q"
                placeholder="Rechercher un projet, un domaine..."
              />
              <button class="btn btn-primary px-3" type="submit">
                <i class="bi bi-search"></i>
              </button>
            </form>
            <div class="d-flex gap-2 mt-2 justify-content-lg-end">
              <a routerLink="/catalogue" class="btn btn-sm btn-light fw-semibold">Catalogue</a>
              <a routerLink="/besoins" class="btn btn-sm btn-outline-light">Besoins ouverts</a>
            </div>
          </div>
        </div>
      </section>

      <div *ngIf="loading" class="alert alert-light border text-center">Chargement des données...</div>
      <div *ngIf="error" class="alert alert-danger">{{ error }}</div>

      <ng-container *ngIf="data">
        <!-- KPIs -->
        <section class="row g-3 mb-4">
          <div class="col-6 col-lg-3">
            <div class="fr-card p-3 h-100 d-flex align-items-center gap-3">
              <div class="fr-kpi-icon" style="background:#e0f2fe; color:#0369a1;">
                <i class="bi bi-journal-richtext"></i>
              </div>
              <div>
                <div class="fs-3 fw-bold lh-1">{{ data.projetsPublies }}</div>
                <div class="small text-secondary">Projets publiés</div>
              </div>
            </div>
          </div>
          <div class="col-6 col-lg-3">
            <div class="fr-card p-3 h-100 d-flex align-items-center gap-3">
              <div class="fr-kpi-icon" style="background:#dcfce7; color:#15803d;">
                <i class="bi bi-briefcase"></i>
              </div>
              <div>
                <div class="fs-3 fw-bold lh-1">{{ data.besoinsOuverts }}</div>
                <div class="small text-secondary">Besoins ouverts</div>
              </div>
            </div>
          </div>
          <div class="col-6 col-lg-3">
            <div class="fr-card p-3 h-100 d-flex align-items-center gap-3">
              <div class="fr-kpi-icon" style="background:#fef3c7; color:#b45309;">
                <i class="bi bi-patch-check"></i>
              </div>
              <div>
                <div class="fs-5 fw-bold lh-1">100 %</div>
                <div class="small text-secondary">Contenus vérifiés</div>
              </div>
            </div>
          </div>
          <div class="col-6 col-lg-3">
            <div class="fr-card p-3 h-100 d-flex align-items-center gap-3">
              <div class="fr-kpi-icon" style="background:#f1f5f9; color:#0f3d3e;">
                <i class="bi bi-people"></i>
              </div>
              <div>
                <div class="fs-5 fw-bold lh-1">EPO & Terrain</div>
                <div class="small text-secondary">Étudiants + Structures</div>
              </div>
            </div>
          </div>
        </section>

        <!-- COMMENT ÇA MARCHE -->
        <section class="fr-card p-4 mb-4">
          <div class="d-flex justify-content-between align-items-center mb-3">
            <h2 class="h5 fr-section-title mb-0">Comment fonctionne FasoRelais ?</h2>
            <span class="fr-badge fr-badge-primary">4 étapes clés</span>
          </div>
          <div class="row g-3">
            <div class="col-12 col-md-6 col-lg-3">
              <div class="fr-meta-box h-100">
                <div class="fw-bold mb-1"><span class="fr-section-badge me-2">1</span>Collecte</div>
                <div class="text-secondary">Les structures expriment un problème réel du terrain.</div>
              </div>
            </div>
            <div class="col-12 col-md-6 col-lg-3">
              <div class="fr-meta-box h-100">
                <div class="fw-bold mb-1"><span class="fr-section-badge me-2">2</span>Vérification</div>
                <div class="text-secondary">L’administration confirme le besoin avec la structure.</div>
              </div>
            </div>
            <div class="col-12 col-md-6 col-lg-3">
              <div class="fr-meta-box h-100">
                <div class="fw-bold mb-1"><span class="fr-section-badge me-2">3</span>Projet</div>
                <div class="text-secondary">Un étudiant choisit un sujet et dépose son PDF.</div>
              </div>
            </div>
            <div class="col-12 col-md-6 col-lg-3">
              <div class="fr-meta-box h-100">
                <div class="fw-bold mb-1"><span class="fr-section-badge me-2">4</span>Publication</div>
                <div class="text-secondary">Après validation, la fiche devient publique et partageable.</div>
              </div>
            </div>
          </div>
        </section>

        <!-- DERNIERS PROJETS -->
        <section class="mb-4">
          <div class="d-flex justify-content-between align-items-center mb-3">
            <div>
              <h2 class="h5 fr-section-title mb-0">Dernières publications</h2>
              <div class="small text-secondary">Projets PFE, PFA et recherche validés</div>
            </div>
            <a routerLink="/catalogue" class="btn btn-sm btn-outline-primary">Tout le catalogue</a>
          </div>

          <div *ngIf="data.derniersProjets.length === 0" class="fr-card p-4 text-center text-secondary">
            Aucun projet publié pour le moment.
          </div>

          <div class="row g-3">
            <div class="col-12 col-md-6 col-lg-4" *ngFor="let p of data.derniersProjets">
              <article class="fr-card fr-card-hover p-3 h-100 d-flex flex-column">
                <div class="d-flex justify-content-between align-items-center mb-2">
                  <span class="fr-badge fr-badge-primary">{{ p.type }}</span>
                  <span class="small text-secondary" *ngIf="p.annee">{{ p.annee }}</span>
                </div>
                <h3 class="h6 fw-bold mb-1">{{ p.titre }}</h3>
                <div class="small text-secondary mb-2">
                  <i class="bi bi-person me-1"></i>{{ p.auteurNom }}
                </div>
                <p class="small text-secondary text-clamp-3 mb-3">{{ p.resume || 'Résumé non renseigné.' }}</p>
                <div class="mt-auto d-flex align-items-center gap-2">
                  <a [routerLink]="['/projets', p.id]" class="btn btn-sm btn-primary">Voir la fiche</a>
                  <button type="button" class="btn btn-sm btn-outline-success" (click)="partager(p.titre, p.id)">
                    <i class="bi bi-whatsapp"></i>
                  </button>
                  <span class="small text-secondary ms-auto" *ngIf="p.taillePdf">
                    {{ p.taillePdf | fileSize }}
                  </span>
                </div>
              </article>
            </div>
          </div>
        </section>

        <!-- BESOINS RÉCENTS -->
        <section>
          <div class="d-flex justify-content-between align-items-center mb-3">
            <div>
              <h2 class="h5 fr-section-title mb-0">Besoins récents du terrain</h2>
              <div class="small text-secondary">Sujets vérifiés ouverts aux étudiants</div>
            </div>
            <a routerLink="/besoins" class="btn btn-sm btn-outline-primary">Tous les besoins</a>
          </div>

          <div *ngIf="data.besoinsRecents.length === 0" class="fr-card p-4 text-center text-secondary">
            Aucun besoin ouvert pour le moment.
          </div>

          <div class="row g-3">
            <div class="col-12 col-md-6" *ngFor="let b of data.besoinsRecents">
              <article class="fr-card fr-card-hover p-3 h-100 d-flex flex-column">
                <div class="d-flex justify-content-between align-items-center mb-2">
                  <span class="fr-badge fr-badge-success"><i class="bi bi-check-circle"></i> Besoin vérifié</span>
                  <span class="small text-secondary" *ngIf="b.lieu"><i class="bi bi-geo-alt me-1"></i>{{ b.lieu }}</span>
                </div>
                <h3 class="h6 fw-bold mb-1">{{ b.titre }}</h3>
                <div class="small text-secondary mb-2" *ngIf="b.structureNom">
                  <i class="bi bi-building me-1"></i>{{ b.structureNom }}
                </div>
                <p class="small text-secondary text-clamp-3 mb-3">{{ b.probleme }}</p>
                <div class="mt-auto d-flex align-items-center justify-content-between">
                  <a [routerLink]="['/besoins']" class="btn btn-sm btn-outline-primary">Voir les détails</a>
                  <code class="small text-secondary" *ngIf="b.codeSuivi">{{ b.codeSuivi }}</code>
                </div>
              </article>
            </div>
          </div>
        </section>
      </ng-container>
    </div>
  `
})
export class AccueilComponent implements OnInit {
  data?: AccueilResponse;
  loading = true;
  error = '';
  q = '';

  constructor(private accueilService: AccueilService, private router: Router) {}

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

  rechercher(): void {
    this.router.navigate(['/catalogue'], { queryParams: this.q.trim() ? { q: this.q.trim() } : {} });
  }

  partager(titre: string, id: number): void {
    const url = `${window.location.origin}/projets/${id}`;
    WhatsappUtil.share(`Projet FasoRelais : ${titre}`, url);
  }
}
TS

echo "==> 5. Catalogue professionnel"
cat << 'TS' > "$FE/features/catalogue/catalogue.component.ts"
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { ProjetService } from '../../core/services/projet.service';
import { Projet } from '../../core/models/projet.model';
import { FileSizePipe } from '../../shared/pipes/file-size.pipe';
import { WhatsappUtil } from '../../shared/utils/whatsapp.util';

@Component({
  selector: 'app-catalogue',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink, FileSizePipe],
  template: `
    <div class="page-wrap">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
        <div>
          <h1 class="h4 fr-section-title mb-0">Catalogue des projets</h1>
          <p class="small text-secondary mb-0">Projets PFE, PFA et recherche validés par l’administration</p>
        </div>
        <a routerLink="/depot" class="btn btn-primary btn-sm">
          <i class="bi bi-plus-lg me-1"></i>Déposer un projet
        </a>
      </div>

      <div class="fr-card p-3 p-md-4 mb-4">
        <form (ngSubmit)="rechercher()" class="row g-2 align-items-end">
          <div class="col-12 col-lg-4">
            <label class="form-label">Mot-clé</label>
            <div class="input-group">
              <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
              <input class="form-control" name="q" [(ngModel)]="filtres.q" placeholder="Titre, résumé, domaine..." />
            </div>
          </div>
          <div class="col-6 col-lg-2">
            <label class="form-label">Type</label>
            <select class="form-select" name="type" [(ngModel)]="filtres.type">
              <option value="">Tous</option>
              <option value="PFE">PFE</option>
              <option value="PFA">PFA</option>
              <option value="RECHERCHE">Recherche</option>
            </select>
          </div>
          <div class="col-6 col-lg-2">
            <label class="form-label">Domaine</label>
            <input class="form-control" name="domaine" [(ngModel)]="filtres.domaine" placeholder="Ex: Agriculture" />
          </div>
          <div class="col-6 col-lg-2">
            <label class="form-label">Année</label>
            <input type="number" class="form-control" name="annee" [(ngModel)]="filtres.annee" placeholder="2026" />
          </div>
          <div class="col-6 col-lg-2 d-flex gap-2">
            <button class="btn btn-primary flex-grow-1" type="submit">Filtrer</button>
            <button class="btn btn-outline-secondary" type="button" title="Réinitialiser" (click)="reinitialiser()">
              <i class="bi bi-arrow-counterclockwise"></i>
            </button>
          </div>
        </form>
      </div>

      <div *ngIf="loading" class="alert alert-light border text-center">Chargement...</div>
      <div *ngIf="error" class="alert alert-danger">{{ error }}</div>

      <div *ngIf="!loading && !error && projets.length === 0" class="fr-card p-5 text-center text-secondary">
        <i class="bi bi-inbox fs-1 d-block mb-2"></i>
        Aucun projet ne correspond à votre recherche.
      </div>

      <div class="row g-3">
        <div class="col-12 col-md-6 col-lg-4" *ngFor="let p of projets">
          <article class="fr-card fr-card-hover p-3 h-100 d-flex flex-column">
            <div class="d-flex justify-content-between align-items-center mb-2">
              <span class="fr-badge fr-badge-primary">{{ p.type }}</span>
              <span class="small text-secondary" *ngIf="p.annee">{{ p.annee }}</span>
            </div>
            <h2 class="h6 fw-bold mb-1">{{ p.titre }}</h2>
            <div class="small text-secondary mb-2">
              <i class="bi bi-person me-1"></i>{{ p.auteurNom }}
            </div>
            <div class="small text-secondary mb-2" *ngIf="p.domaine || p.ville">
              <span *ngIf="p.domaine"><i class="bi bi-tag me-1"></i>{{ p.domaine }}</span>
              <span *ngIf="p.domaine && p.ville"> · </span>
              <span *ngIf="p.ville"><i class="bi bi-geo-alt me-1"></i>{{ p.ville }}</span>
            </div>
            <p class="small text-secondary text-clamp-3 mb-3">{{ p.resume || 'Pas de résumé.' }}</p>
            <div class="mt-auto d-flex align-items-center gap-2">
              <a [routerLink]="['/projets', p.id]" class="btn btn-sm btn-primary">Fiche projet</a>
              <button type="button" class="btn btn-sm btn-outline-success" (click)="partager(p)">
                <i class="bi bi-whatsapp"></i>
              </button>
              <span class="small text-secondary ms-auto" *ngIf="p.taillePdf">{{ p.taillePdf | fileSize }}</span>
            </div>
          </article>
        </div>
      </div>

      <div class="d-flex justify-content-between align-items-center mt-4" *ngIf="totalPages > 1">
        <button class="btn btn-sm btn-outline-secondary" [disabled]="page === 0" (click)="changerPage(page - 1)">
          <i class="bi bi-chevron-left"></i> Précédent
        </button>
        <span class="small text-secondary">Page {{ page + 1 }} sur {{ totalPages }}</span>
        <button class="btn btn-sm btn-outline-secondary" [disabled]="page + 1 >= totalPages" (click)="changerPage(page + 1)">
          Suivant <i class="bi bi-chevron-right"></i>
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
  totalPages = 0;
  filtres = { q: '', type: '', domaine: '', annee: null as number | null, ville: '' };

  constructor(private projetService: ProjetService, private route: ActivatedRoute) {}

  ngOnInit(): void {
    this.route.queryParamMap.subscribe(params => {
      const q = params.get('q');
      if (q) this.filtres.q = q;
      this.charger();
    });
  }

  rechercher(): void { this.page = 0; this.charger(); }
  reinitialiser(): void {
    this.filtres = { q: '', type: '', domaine: '', annee: null, ville: '' };
    this.page = 0;
    this.charger();
  }
  changerPage(p: number): void { this.page = p; this.charger(); }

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
        this.totalPages = res.totalPages;
        this.loading = false;
      },
      error: (err) => {
        this.error = err.message || 'Erreur chargement catalogue';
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

echo "==> 6. Fiche projet professionnelle (2 colonnes)"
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
    <div class="page-wrap">
      <div class="mb-3">
        <a routerLink="/catalogue" class="small text-decoration-none text-secondary">
          <i class="bi bi-arrow-left me-1"></i>Retour au catalogue
        </a>
      </div>

      <div *ngIf="loading" class="alert alert-light border text-center">Chargement de la fiche...</div>
      <div *ngIf="error" class="alert alert-danger">{{ error }}</div>

      <div class="row g-4" *ngIf="projet">
        <div class="col-12 col-lg-8">
          <article class="fr-card p-4">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
              <span class="fr-badge fr-badge-primary">{{ projet.type }}</span>
              <span class="small text-secondary" *ngIf="projet.annee">Année {{ projet.annee }}</span>
            </div>
            <h1 class="h4 fw-bold mb-3">{{ projet.titre }}</h1>

            <div class="fr-meta-box mb-4" *ngIf="projet.resume">
              <div class="fw-semibold mb-1 small text-uppercase text-secondary">Résumé</div>
              <p class="mb-0 text-secondary" style="white-space: pre-line">{{ projet.resume }}</p>
            </div>

            <div class="d-flex flex-wrap gap-2">
              <a *ngIf="projet.pdfDisponible && projet.pdfUrl" [href]="pdfUrl(projet.id)" target="_blank" rel="noopener" class="btn btn-primary">
                <i class="bi bi-file-earmark-pdf me-1"></i>Ouvrir le PDF
                <span class="small opacity-75 ms-1" *ngIf="projet.taillePdf">({{ projet.taillePdf | fileSize }})</span>
              </a>
              <button type="button" class="btn btn-outline-success" (click)="partager()">
                <i class="bi bi-whatsapp me-1"></i>Partager sur WhatsApp
              </button>
            </div>
          </article>
        </div>

        <div class="col-12 col-lg-4">
          <aside class="fr-card p-4 mb-3">
            <h2 class="h6 fw-bold mb-3">Informations clés</h2>
            <ul class="list-unstyled d-grid gap-2 mb-0 small">
              <li><i class="bi bi-person me-2 text-secondary"></i><strong>Auteur :</strong> {{ projet.auteurNom }}</li>
              <li *ngIf="projet.encadrant"><i class="bi bi-mortarboard me-2 text-secondary"></i><strong>Encadrant :</strong> {{ projet.encadrant }}</li>
              <li *ngIf="projet.domaine"><i class="bi bi-tag me-2 text-secondary"></i><strong>Domaine :</strong> {{ projet.domaine }}</li>
              <li *ngIf="projet.ville"><i class="bi bi-geo-alt me-2 text-secondary"></i><strong>Ville :</strong> {{ projet.ville }}</li>
              <li *ngIf="projet.datePublication"><i class="bi bi-calendar-check me-2 text-secondary"></i><strong>Publié le :</strong> {{ projet.datePublication | date:'dd/MM/yyyy' }}</li>
            </ul>
          </aside>

          <aside class="fr-card p-4" *ngIf="projet.contactEmail || projet.contactTelephone">
            <h2 class="h6 fw-bold mb-3">Contact auteur</h2>
            <p class="small text-secondary mb-2">Coordonnées affichées avec l’accord de l’auteur.</p>
            <div class="small mb-1" *ngIf="projet.contactEmail">
              <i class="bi bi-envelope me-2"></i><a [href]="'mailto:' + projet.contactEmail">{{ projet.contactEmail }}</a>
            </div>
            <div class="small" *ngIf="projet.contactTelephone">
              <i class="bi bi-telephone me-2"></i>{{ projet.contactTelephone }}
            </div>
          </aside>
        </div>
      </div>
    </div>
  `
})
export class ProjetDetailComponent implements OnInit {
  projet?: Projet;
  loading = true;
  error = '';

  constructor(private route: ActivatedRoute, private projetService: ProjetService) {}

  ngOnInit(): void {
    const id = Number(this.route.snapshot.paramMap.get('id'));
    if (!id) { this.error = 'Identifiant invalide'; this.loading = false; return; }
    this.projetService.consulterPublie(id).subscribe({
      next: (p) => { this.projet = p; this.loading = false; },
      error: (err) => { this.error = err.message || 'Projet introuvable'; this.loading = false; }
    });
  }

  pdfUrl(id: number): string { return this.projetService.pdfUrl(id); }
  partager(): void {
    if (!this.projet) return;
    const url = `${window.location.origin}/projets/${this.projet.id}`;
    WhatsappUtil.share(`Projet FasoRelais (${this.projet.type}) : ${this.projet.titre}`, url);
  }
}
TS

echo "==> 7. Besoins du terrain : structuration automatique des thèmes EPO"
cat << 'TS' > "$FE/features/besoins/besoins.component.ts"
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { BesoinService } from '../../core/services/besoin.service';
import { Besoin } from '../../core/models/besoin.model';

interface DetailItem { label: string; value: string; }

@Component({
  selector: 'app-besoins',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  template: `
    <div class="page-wrap">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
        <div>
          <h1 class="h4 fr-section-title mb-0">Besoins du terrain</h1>
          <p class="small text-secondary mb-0">Problèmes réels et sujets tutorés vérifiés par l’administration</p>
        </div>
        <a routerLink="/depot" class="btn btn-primary btn-sm">
          <i class="bi bi-plus-lg me-1"></i>Proposer un besoin
        </a>
      </div>

      <div class="fr-card p-3 mb-4">
        <form (ngSubmit)="rechercher()" class="row g-2 align-items-center">
          <div class="col-12 col-md-8">
            <div class="input-group">
              <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
              <input class="form-control" name="q" [(ngModel)]="q" placeholder="Rechercher un thème, une structure, un outil (Ansible, DNS, EPO...)..." />
            </div>
          </div>
          <div class="col-12 col-md-4 d-flex gap-2">
            <button class="btn btn-primary flex-grow-1" type="submit">Rechercher</button>
            <button class="btn btn-outline-secondary" type="button" (click)="q=''; rechercher()">Effacer</button>
          </div>
        </form>
      </div>

      <div *ngIf="loading" class="alert alert-light border text-center">Chargement...</div>
      <div *ngIf="error" class="alert alert-danger">{{ error }}</div>

      <div *ngIf="!loading && !error && besoins.length === 0" class="fr-card p-5 text-center text-secondary">
        Aucun besoin ouvert pour le moment.
      </div>

      <div class="d-grid gap-3">
        <article class="fr-card fr-card-hover p-4" *ngFor="let b of besoins">
          <div class="d-flex flex-wrap justify-content-between align-items-start gap-2 mb-2">
            <div class="d-flex flex-wrap align-items-center gap-2">
              <span class="fr-badge fr-badge-success"><i class="bi bi-check-circle"></i> Besoin vérifié</span>
              <span class="fr-badge fr-badge-neutral" *ngIf="b.codeSuivi"><i class="bi bi-hash"></i>{{ b.codeSuivi }}</span>
            </div>
            <span class="small text-secondary" *ngIf="b.lieu"><i class="bi bi-geo-alt me-1"></i>{{ b.lieu }}</span>
          </div>

          <h2 class="h5 fw-bold mb-2">{{ b.titre }}</h2>

          <div class="small text-secondary mb-3" *ngIf="b.structureNom">
            <i class="bi bi-building me-1"></i>
            <strong>{{ b.structureNom }}</strong>
            <span *ngIf="b.structureType"> — {{ b.structureType }}</span>
          </div>

          <div class="fr-meta-box mb-3">
            <div class="fw-semibold small text-uppercase text-secondary mb-1">Description du problème</div>
            <p class="mb-0 text-secondary" style="white-space: pre-line">{{ b.probleme }}</p>
          </div>

          <!-- Détails structurés (Outils, Livrables, Niveau, etc.) -->
          <ng-container *ngIf="parseDetails(b.contraintes).length > 0">
            <div class="row g-2 mb-3">
              <div class="col-12 col-md-6" *ngFor="let item of parseDetails(b.contraintes)">
                <div class="fr-meta-box h-100">
                  <div class="fw-semibold small text-secondary mb-1">{{ item.label }}</div>
                  <div class="small">{{ item.value }}</div>
                </div>
              </div>
            </div>
          </ng-container>

          <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 pt-2 border-top">
            <div class="small">
              <ng-container *ngIf="b.structureContact">
                <i class="bi bi-telephone me-1 text-success"></i><strong>Contact :</strong> {{ b.structureContact }}
              </ng-container>
              <span *ngIf="!b.structureContact" class="text-secondary">
                <i class="bi bi-lock me-1"></i>Coordonnées masquées (accord requis)
              </span>
            </div>
            <a routerLink="/depot" class="btn btn-sm btn-outline-primary">
              <i class="bi bi-send me-1"></i>Proposer ce sujet / projet
            </a>
          </div>
        </article>
      </div>

      <div class="d-flex justify-content-between align-items-center mt-4" *ngIf="totalPages > 1">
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
  size = 20;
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

  parseDetails(raw?: string | null): DetailItem[] {
    if (!raw || !raw.trim()) return [];
    const parts = raw.split('|').map(x => x.trim()).filter(Boolean);
    const items: DetailItem[] = [];
    for (const part of parts) {
      const idx = part.indexOf(':');
      if (idx > 0) {
        const label = part.slice(0, idx).trim();
        const value = part.slice(idx + 1).trim();
        if (['Niveau', 'Module', 'Année', 'Outils', 'Livrables'].includes(label)) {
          items.push({ label, value });
        }
      }
    }
    if (items.length === 0) {
      return [{ label: 'Contraintes', value: raw }];
    }
    return items;
  }
}
TS

echo "==> 8. Formulaire de dépôt professionnel (sections numérotées + workflow latéral)"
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
    <div class="page-wrap">
      <div class="mb-4">
        <h1 class="h4 fr-section-title mb-1">Déposer sur FasoRelais</h1>
        <p class="small text-secondary mb-0">
          Chaque dépôt est contrôlé par l’administration avant publication.
        </p>
      </div>

      <div class="row g-4">
        <!-- Colonne formulaire -->
        <div class="col-12 col-lg-8">
          <div class="fr-card p-3 p-md-4">
            <ul class="nav fr-pills gap-2 mb-4">
              <li class="nav-item">
                <button type="button" class="nav-link" [class.active]="onglet === 'projet'" (click)="onglet = 'projet'">
                  <i class="bi bi-journal-code me-1"></i>Projet étudiant (PFE / PFA)
                </button>
              </li>
              <li class="nav-item">
                <button type="button" class="nav-link" [class.active]="onglet === 'besoin'" (click)="onglet = 'besoin'">
                  <i class="bi bi-building-add me-1"></i>Besoin du terrain
                </button>
              </li>
            </ul>

            <!-- ================= FORMULAIRE PROJET ================= -->
            <div *ngIf="onglet === 'projet'">
              <div *ngIf="projetSuccess" class="fr-card p-4 text-center border-success">
                <i class="bi bi-check-circle-fill text-success fs-1 mb-2"></i>
                <h2 class="h5 fw-bold">Projet déposé avec succès</h2>
                <p class="text-secondary mb-3">
                  Statut actuel : <span class="fr-badge fr-badge-warning">{{ projetSuccess.statut }}</span><br>
                  Votre fiche est en file d’attente de validation par l’administration.
                </p>
                <div class="d-flex justify-content-center gap-2">
                  <a routerLink="/catalogue" class="btn btn-outline-primary btn-sm">Retour au catalogue</a>
                  <button class="btn btn-primary btn-sm" (click)="projetSuccess = null">Nouveau dépôt</button>
                </div>
              </div>

              <div *ngIf="projetError" class="alert alert-danger"><i class="bi bi-exclamation-triangle me-1"></i>{{ projetError }}</div>

              <form *ngIf="!projetSuccess" (ngSubmit)="submitProjet()">
                <!-- Section 1 -->
                <div class="d-flex align-items-center gap-2 mb-3">
                  <span class="fr-section-badge">1</span>
                  <h2 class="h6 fw-bold mb-0">Informations générales du projet</h2>
                </div>
                <div class="row g-3 mb-4">
                  <div class="col-12">
                    <label class="form-label">Titre du projet <span class="text-danger">*</span></label>
                    <input class="form-control" name="titre" [(ngModel)]="projet.titre" required maxlength="200" placeholder="Ex: Plateforme de suivi des coopératives agricoles" />
                  </div>
                  <div class="col-12 col-md-4">
                    <label class="form-label">Type de projet <span class="text-danger">*</span></label>
                    <select class="form-select" name="type" [(ngModel)]="projet.type" required>
                      <option value="PFE">PFE — Projet de fin d’études</option>
                      <option value="PFA">PFA — Projet de fin d’année</option>
                      <option value="RECHERCHE">Recherche</option>
                    </select>
                  </div>
                  <div class="col-6 col-md-4">
                    <label class="form-label">Année académique</label>
                    <input type="number" class="form-control" name="annee" [(ngModel)]="projet.annee" min="2000" max="2100" />
                  </div>
                  <div class="col-6 col-md-4">
                    <label class="form-label">Domaine</label>
                    <input class="form-control" name="domaine" [(ngModel)]="projet.domaine" placeholder="Agriculture, Santé, Réseaux..." maxlength="120" />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Ville / Localisation</label>
                    <input class="form-control" name="ville" [(ngModel)]="projet.ville" placeholder="Ouagadougou, Koudougou..." maxlength="100" />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Encadrant</label>
                    <input class="form-control" name="encadrant" [(ngModel)]="projet.encadrant" placeholder="Nom de l’enseignant / encadrant" maxlength="180" />
                  </div>
                  <div class="col-12">
                    <label class="form-label">Résumé du projet</label>
                    <textarea class="form-control" rows="4" name="resume" [(ngModel)]="projet.resume" placeholder="Présentez le contexte, l’objectif et les résultats obtenus..."></textarea>
                  </div>
                </div>

                <!-- Section 2 -->
                <div class="d-flex align-items-center gap-2 mb-3">
                  <span class="fr-section-badge">2</span>
                  <h2 class="h6 fw-bold mb-0">Auteur et coordonnées</h2>
                </div>
                <div class="row g-3 mb-4">
                  <div class="col-12 col-md-4">
                    <label class="form-label">Nom complet de l’auteur <span class="text-danger">*</span></label>
                    <input class="form-control" name="auteurNom" [(ngModel)]="projet.auteurNom" required maxlength="180" />
                  </div>
                  <div class="col-12 col-md-4">
                    <label class="form-label">Adresse e-mail</label>
                    <input type="email" class="form-control" name="auteurEmail" [(ngModel)]="projet.auteurEmail" placeholder="etudiant@exemple.bf" />
                  </div>
                  <div class="col-12 col-md-4">
                    <label class="form-label">Numéro de téléphone</label>
                    <input class="form-control" name="auteurTelephone" [(ngModel)]="projet.auteurTelephone" placeholder="+226 ..." />
                  </div>
                </div>

                <!-- Section 3 -->
                <div class="d-flex align-items-center gap-2 mb-3">
                  <span class="fr-section-badge">3</span>
                  <h2 class="h6 fw-bold mb-0">Document PDF du projet</h2>
                </div>
                <div class="fr-upload-box mb-2">
                  <i class="bi bi-file-earmark-pdf fs-2 text-primary d-block mb-1"></i>
                  <div class="fw-semibold small mb-1">Sélectionnez le fichier PDF (max 10 Mo)</div>
                  <input type="file" class="form-control form-control-sm mx-auto" style="max-width: 360px;" accept="application/pdf,.pdf" (change)="onPdfSelected($event)" />
                  <div class="small text-success mt-2" *ngIf="pdfFile">
                    <i class="bi bi-check2-circle me-1"></i>
                    {{ pdfFile.name }} — {{ (pdfFile.size / 1024 / 1024) | number:'1.2-2' }} Mo
                  </div>
                </div>
                <div class="small text-secondary mb-4">
                  Seuls les fichiers PDF valides sont acceptés. Le fichier est stocké de manière sécurisée.
                </div>

                <!-- Section 4 -->
                <div class="d-flex align-items-center gap-2 mb-3">
                  <span class="fr-section-badge">4</span>
                  <h2 class="h6 fw-bold mb-0">Diffusion et consentement</h2>
                </div>
                <div class="fr-meta-box mb-4">
                  <div class="form-check">
                    <input class="form-check-input" type="checkbox" id="consentProjet" name="consentementContact" [(ngModel)]="projet.consentementContact" required />
                    <label class="form-check-label small" for="consentProjet">
                      J’autorise la diffusion du projet sur FasoRelais et l’affichage de mes coordonnées de contact. <span class="text-danger">*</span>
                    </label>
                  </div>
                </div>

                <button class="btn btn-primary w-100 py-2 fw-semibold" type="submit" [disabled]="projetLoading">
                  <i class="bi bi-cloud-arrow-up me-1"></i>
                  {{ projetLoading ? 'Envoi en cours...' : 'Soumettre le projet pour validation' }}
                </button>
              </form>
            </div>

            <!-- ================= FORMULAIRE BESOIN ================= -->
            <div *ngIf="onglet === 'besoin'">
              <div *ngIf="besoinSuccess" class="fr-card p-4 text-center border-success">
                <i class="bi bi-check-circle-fill text-success fs-1 mb-2"></i>
                <h2 class="h5 fw-bold">Besoin enregistré</h2>
                <p class="text-secondary mb-2">
                  Statut : <span class="fr-badge fr-badge-warning">{{ besoinSuccess.statut }}</span>
                </p>
                <div class="fr-meta-box d-inline-block px-4 mb-3">
                  <div class="small text-secondary">Code de suivi</div>
                  <div class="fs-5 fw-bold"><code>{{ besoinSuccess.codeSuivi }}</code></div>
                </div>
                <div class="d-flex justify-content-center gap-2">
                  <button class="btn btn-primary btn-sm" (click)="resetBesoin()">Nouveau besoin</button>
                  <a routerLink="/besoins" class="btn btn-outline-primary btn-sm">Voir les besoins</a>
                </div>
              </div>

              <div *ngIf="besoinError" class="alert alert-danger"><i class="bi bi-exclamation-triangle me-1"></i>{{ besoinError }}</div>

              <form *ngIf="!besoinSuccess" (ngSubmit)="submitBesoin()">
                <div class="d-flex align-items-center gap-2 mb-3">
                  <span class="fr-section-badge">1</span>
                  <h2 class="h6 fw-bold mb-0">Description du besoin terrain</h2>
                </div>
                <div class="row g-3 mb-4">
                  <div class="col-12">
                    <label class="form-label">Titre du besoin <span class="text-danger">*</span></label>
                    <input class="form-control" name="btitre" [(ngModel)]="besoin.titre" required maxlength="200" />
                  </div>
                  <div class="col-12">
                    <label class="form-label">Problème constaté <span class="text-danger">*</span></label>
                    <textarea class="form-control" rows="4" name="bprobleme" [(ngModel)]="besoin.probleme" required placeholder="Expliquez le problème rencontré sur le terrain..."></textarea>
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Lieu</label>
                    <input class="form-control" name="blieu" [(ngModel)]="besoin.lieu" placeholder="Ville / quartier / site" />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Contraintes techniques ou budgétaires</label>
                    <input class="form-control" name="bcontraintes" [(ngModel)]="besoin.contraintes" placeholder="Électricité, connexion, budget, langue..." />
                  </div>
                </div>

                <div class="d-flex align-items-center gap-2 mb-3">
                  <span class="fr-section-badge">2</span>
                  <h2 class="h6 fw-bold mb-0">Structure demandeuse</h2>
                </div>
                <div class="row g-3 mb-4">
                  <div class="col-12 col-md-6">
                    <label class="form-label">Nom de la structure <span class="text-danger">*</span></label>
                    <input class="form-control" name="structureNom" [(ngModel)]="besoin.structureNom" required maxlength="180" />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Type de structure <span class="text-danger">*</span></label>
                    <input class="form-control" name="structureType" [(ngModel)]="besoin.structureType" required placeholder="PME, commune, association, coopérative..." />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Ville</label>
                    <input class="form-control" name="structureVille" [(ngModel)]="besoin.structureVille" />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Contact (téléphone / e-mail)</label>
                    <input class="form-control" name="structureContact" [(ngModel)]="besoin.structureContact" />
                  </div>
                </div>

                <div class="fr-meta-box mb-4">
                  <div class="form-check">
                    <input class="form-check-input" type="checkbox" id="consentBesoin" name="consentementAffichageCoordonnees" [(ngModel)]="besoin.consentementAffichageCoordonnees" />
                    <label class="form-check-label small" for="consentBesoin">
                      J’autorise l’affichage public des coordonnées de la structure sur la fiche besoin.
                    </label>
                  </div>
                </div>

                <button class="btn btn-primary w-100 py-2 fw-semibold" type="submit" [disabled]="besoinLoading">
                  <i class="bi bi-check2-circle me-1"></i>
                  {{ besoinLoading ? 'Enregistrement...' : 'Enregistrer le besoin' }}
                </button>
              </form>
            </div>
          </div>
        </div>

        <!-- Colonne latérale : règles -->
        <div class="col-12 col-lg-4">
          <aside class="fr-card p-4 mb-3">
            <h2 class="h6 fw-bold mb-3"><i class="bi bi-shield-check text-primary me-1"></i>Processus de validation</h2>
            <ol class="small text-secondary ps-3 mb-0 d-grid gap-2">
              <li><strong>Dépôt en ligne :</strong> vous remplissez la fiche et joignez le PDF.</li>
              <li><strong>Vérification :</strong> l’administration contrôle les informations.</li>
              <li><strong>Publication :</strong> après accord, la fiche devient visible dans le catalogue ou les besoins.</li>
            </ol>
          </aside>

          <aside class="fr-card p-4">
            <h2 class="h6 fw-bold mb-2"><i class="bi bi-info-circle text-primary me-1"></i>Règles de confiance</h2>
            <ul class="small text-secondary ps-3 mb-0 d-grid gap-2">
              <li>Aucune publication sans accord de l’auteur.</li>
              <li>Auteur toujours cité.</li>
              <li>Contenus confidentiels : accord de l’entreprise requis.</li>
              <li>PDF uniquement, 10 Mo maximum.</li>
            </ul>
          </aside>
        </div>
      </div>
    </div>
  `
})
export class DepotComponent {
  onglet: 'projet' | 'besoin' = 'projet';

  projet = {
    titre: '', type: 'PFE', resume: '', annee: new Date().getFullYear(),
    domaine: '', ville: '', auteurNom: '', auteurEmail: '', auteurTelephone: '',
    encadrant: '', consentementContact: false
  };
  pdfFile: File | null = null;
  projetLoading = false;
  projetError = '';
  projetSuccess: any = null;

  besoin = {
    titre: '', probleme: '', lieu: '', contraintes: '',
    structureNom: '', structureType: '', structureVille: '',
    structureContact: '', consentementAffichageCoordonnees: false
  };
  besoinLoading = false;
  besoinError = '';
  besoinSuccess: any = null;

  constructor(private projetService: ProjetService, private besoinService: BesoinService) {}

  onPdfSelected(event: Event): void {
    const input = event.target as HTMLInputElement;
    this.pdfFile = input.files && input.files.length ? input.files[0] : null;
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
      next: (res) => { this.projetSuccess = res; this.projetLoading = false; },
      error: (err) => { this.projetError = err.message || 'Erreur lors du dépôt'; this.projetLoading = false; }
    });
  }

  submitBesoin(): void {
    this.besoinError = '';
    this.besoinLoading = true;
    this.besoinService.deposer(this.besoin).subscribe({
      next: (res) => { this.besoinSuccess = res; this.besoinLoading = false; },
      error: (err) => { this.besoinError = err.message || 'Erreur lors de l’enregistrement'; this.besoinLoading = false; }
    });
  }

  resetBesoin(): void {
    this.besoinSuccess = null;
    this.besoin = {
      titre: '', probleme: '', lieu: '', contraintes: '',
      structureNom: '', structureType: '', structureVille: '',
      structureContact: '', consentementAffichageCoordonnees: false
    };
  }
}
TS

echo "==> 9. Page Informations professionnelle"
cat << 'TS' > "$FE/features/informations/informations.component.ts"
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { InformationService, FaqItem } from '../../core/services/information.service';

@Component({
  selector: 'app-informations',
  standalone: true,
  imports: [CommonModule],
  template: `
    <div class="page-wrap">
      <div class="fr-hero mb-4 p-4">
        <h1 class="h3 fw-bold mb-1">À propos de FasoRelais</h1>
        <p class="mb-0 opacity-75">
          Relier la formation supérieure burkinabè aux besoins concrets du terrain.
        </p>
      </div>

      <div class="row g-4 mb-4">
        <div class="col-12 col-md-6">
          <div class="fr-card p-4 h-100">
            <h2 class="h6 fw-bold mb-2"><i class="bi bi-bullseye text-primary me-1"></i>Notre mission</h2>
            <p class="small text-secondary mb-0">
              FasoRelais permet aux étudiants de travailler sur des sujets utiles aux PME,
              communes, associations, coopératives et centres de santé, tout en assurant
              une traçabilité académique (PFE, PFA, recherche).
            </p>
          </div>
        </div>
        <div class="col-12 col-md-6">
          <div class="fr-card p-4 h-100">
            <h2 class="h6 fw-bold mb-2"><i class="bi bi-shield-lock text-primary me-1"></i>Règles de confiance</h2>
            <ul class="small text-secondary mb-0 ps-3 d-grid gap-1">
              <li>Validation humaine obligatoire avant toute publication.</li>
              <li>Auteur toujours cité.</li>
              <li>Coordonnées affichées uniquement avec consentement explicite.</li>
              <li>Fichiers PDF contrôlés (type, taille max 10 Mo).</li>
            </ul>
          </div>
        </div>
      </div>

      <div class="fr-card p-4 mb-4">
        <h2 class="h6 fw-bold mb-3"><i class="bi bi-question-circle text-primary me-1"></i>Questions fréquentes</h2>
        <div *ngIf="faqError" class="alert alert-warning py-2 small">{{ faqError }}</div>
        <div class="accordion" id="faqAccordion" *ngIf="faq.length > 0">
          <div class="accordion-item" *ngFor="let item of faq; let i = index">
            <h2 class="accordion-header">
              <button class="accordion-button collapsed fw-semibold small" type="button"
                      data-bs-toggle="collapse" [attr.data-bs-target]="'#faq-' + i">
                {{ item.q }}
              </button>
            </h2>
            <div [id]="'faq-' + i" class="accordion-collapse collapse" data-bs-parent="#faqAccordion">
              <div class="accordion-body small text-secondary">{{ item.r }}</div>
            </div>
          </div>
        </div>
      </div>

      <div class="fr-card p-4">
        <h2 class="h6 fw-bold mb-2"><i class="bi bi-envelope text-primary me-1"></i>Contact</h2>
        <p class="small text-secondary mb-1">Pour proposer un besoin terrain ou signaler une anomalie :</p>
        <div class="fw-semibold">contact&#64;fasorelais.bf — Ouagadougou, Burkina Faso</div>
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

echo "==> 10. Connexion Admin + Tableau de bord Admin harmonisés"
cat << 'TS' > "$FE/features/admin/login/login.component.ts"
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
    <div class="page-wrap">
      <div class="fr-card p-4 p-md-5 mx-auto" style="max-width: 440px;">
        <div class="text-center mb-4">
          <div class="fr-brand-mark mx-auto mb-2" style="width:48px;height:48px;font-size:1.4rem;">
            <i class="bi bi-shield-lock"></i>
          </div>
          <h1 class="h5 fw-bold mb-1">Espace administration</h1>
          <p class="small text-secondary mb-0">Validation des projets et besoins terrain</p>
        </div>
        <form [formGroup]="form" (ngSubmit)="submit()">
          <div class="mb-3">
            <label class="form-label">Adresse e-mail</label>
            <input type="email" class="form-control" formControlName="email" autocomplete="username" />
          </div>
          <div class="mb-3">
            <label class="form-label">Mot de passe</label>
            <input type="password" class="form-control" formControlName="password" autocomplete="current-password" />
          </div>
          <div *ngIf="error" class="alert alert-danger py-2 small">{{ error }}</div>
          <button class="btn btn-primary w-100 py-2 fw-semibold" [disabled]="form.invalid || loading">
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
      next: () => { this.loading = false; this.router.navigate(['/admin']); },
      error: (err) => { this.error = err.message || 'Identifiants invalides'; this.loading = false; }
    });
  }
}
TS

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
    <div class="page-wrap">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
        <div>
          <h1 class="h4 fr-section-title mb-0">Tableau de bord administration</h1>
          <p class="small text-secondary mb-0">Connecté en tant que : {{ auth.getEmail() }}</p>
        </div>
        <div class="d-flex gap-2">
          <a routerLink="/" class="btn btn-sm btn-outline-secondary"><i class="bi bi-globe me-1"></i>Site public</a>
          <button class="btn btn-sm btn-outline-danger" (click)="logout()"><i class="bi bi-box-arrow-right me-1"></i>Déconnexion</button>
        </div>
      </div>

      <div *ngIf="feedback" class="alert alert-success alert-dismissible">
        <i class="bi bi-check-circle me-1"></i>{{ feedback }}
        <button type="button" class="btn-close" (click)="feedback = ''"></button>
      </div>
      <div *ngIf="error" class="alert alert-danger alert-dismissible">
        <i class="bi bi-exclamation-triangle me-1"></i>{{ error }}
        <button type="button" class="btn-close" (click)="error = ''"></button>
      </div>

      <ul class="nav fr-pills gap-2 mb-4">
        <li class="nav-item">
          <button type="button" class="nav-link" [class.active]="tab === 'projets'" (click)="tab = 'projets'">
            <i class="bi bi-journal-check me-1"></i>Projets en attente
            <span class="badge bg-light text-dark ms-1">{{ projets.length }}</span>
          </button>
        </li>
        <li class="nav-item">
          <button type="button" class="nav-link" [class.active]="tab === 'besoins'" (click)="tab = 'besoins'">
            <i class="bi bi-briefcase me-1"></i>Besoins en attente
            <span class="badge bg-light text-dark ms-1">{{ besoins.length }}</span>
          </button>
        </li>
      </ul>

      <div *ngIf="loading" class="alert alert-light border text-center">Chargement...</div>

      <ng-container *ngIf="!loading && tab === 'projets'">
        <div *ngIf="projets.length === 0" class="fr-card p-5 text-center text-secondary">
          <i class="bi bi-check2-all fs-1 d-block mb-2 text-success"></i>Aucun projet en attente.
        </div>
        <div class="d-grid gap-3">
          <article class="fr-card p-4" *ngFor="let p of projets">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
              <div class="d-flex gap-2">
                <span class="fr-badge fr-badge-primary">{{ p.type }}</span>
                <span class="fr-badge fr-badge-warning">{{ p.statut }}</span>
              </div>
              <span class="small text-secondary" *ngIf="p.taillePdf">PDF : {{ p.taillePdf | fileSize }}</span>
            </div>
            <h2 class="h6 fw-bold mb-2">{{ p.titre }}</h2>
            <div class="fr-meta-box small mb-3">
              <div><strong>Auteur :</strong> {{ p.auteurNom }}</div>
              <div *ngIf="p.contactEmail"><strong>E-mail :</strong> {{ p.contactEmail }}</div>
              <div *ngIf="p.contactTelephone"><strong>Téléphone :</strong> {{ p.contactTelephone }}</div>
              <div *ngIf="p.encadrant"><strong>Encadrant :</strong> {{ p.encadrant }}</div>
            </div>
            <p class="small text-secondary" style="white-space: pre-line">{{ p.resume }}</p>
            <div class="row g-2 align-items-center pt-2 border-top">
              <div class="col-12 col-md-auto">
                <button class="btn btn-sm btn-success w-100" [disabled]="actionLoadingId === p.id" (click)="validerProjet(p)">
                  <i class="bi bi-check-lg me-1"></i>Valider et publier
                </button>
              </div>
              <div class="col-12 col-md">
                <div class="input-group input-group-sm">
                  <input class="form-control" placeholder="Motif de refus obligatoire..." [(ngModel)]="motifsProjet[p.id]" />
                  <button class="btn btn-outline-danger" [disabled]="actionLoadingId === p.id || !(motifsProjet[p.id] || '').trim()" (click)="refuserProjet(p)">
                    Refuser
                  </button>
                </div>
              </div>
            </div>
          </article>
        </div>
      </ng-container>

      <ng-container *ngIf="!loading && tab === 'besoins'">
        <div *ngIf="besoins.length === 0" class="fr-card p-5 text-center text-secondary">
          <i class="bi bi-check2-all fs-1 d-block mb-2 text-success"></i>Aucun besoin en attente.
        </div>
        <div class="d-grid gap-3">
          <article class="fr-card p-4" *ngFor="let b of besoins">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
              <span class="fr-badge fr-badge-warning">{{ b.statut }}</span>
              <code class="small text-secondary" *ngIf="b.codeSuivi">{{ b.codeSuivi }}</code>
            </div>
            <h2 class="h6 fw-bold mb-2">{{ b.titre }}</h2>
            <div class="fr-meta-box small mb-3">
              <div><strong>Structure :</strong> {{ b.structureNom }} ({{ b.structureType }})</div>
              <div *ngIf="b.structureVille"><strong>Ville :</strong> {{ b.structureVille }}</div>
              <div *ngIf="b.structureContact"><strong>Contact :</strong> {{ b.structureContact }}</div>
            </div>
            <p class="small text-secondary" style="white-space: pre-line">{{ b.probleme }}</p>
            <div class="row g-2 align-items-center pt-2 border-top">
              <div class="col-12 col-md-auto">
                <button class="btn btn-sm btn-success w-100" [disabled]="actionLoadingId === b.id" (click)="validerBesoin(b)">
                  <i class="bi bi-check-lg me-1"></i>Vérifier et ouvrir
                </button>
              </div>
              <div class="col-12 col-md">
                <div class="input-group input-group-sm">
                  <input class="form-control" placeholder="Motif de refus obligatoire..." [(ngModel)]="motifsBesoin[b.id]" />
                  <button class="btn btn-outline-danger" [disabled]="actionLoadingId === b.id || !(motifsBesoin[b.id] || '').trim()" (click)="refuserBesoin(b)">
                    Refuser
                  </button>
                </div>
              </div>
            </div>
          </article>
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

  constructor(public auth: AuthService, private adminService: AdminService, private router: Router) {}

  ngOnInit(): void { this.chargerTout(); }

  chargerTout(): void {
    this.loading = true;
    this.adminService.projetsEnAttente().subscribe({
      next: (res) => { this.projets = res.content; },
      error: (err) => (this.error = err.message || 'Erreur chargement')
    });
    this.adminService.besoinsEnAttente().subscribe({
      next: (res) => { this.besoins = res.content; this.loading = false; },
      error: (err) => { this.error = err.message || 'Erreur chargement'; this.loading = false; }
    });
  }

  validerProjet(p: Projet): void {
    this.actionLoadingId = p.id; this.error = ''; this.feedback = '';
    this.adminService.validerProjet(p.id).subscribe({
      next: () => { this.projets = this.projets.filter(x => x.id !== p.id); this.feedback = `Projet « ${p.titre} » validé et publié.`; this.actionLoadingId = null; },
      error: (err) => { this.error = err.message || 'Erreur validation'; this.actionLoadingId = null; }
    });
  }

  refuserProjet(p: Projet): void {
    const motif = (this.motifsProjet[p.id] || '').trim();
    if (!motif) { this.error = 'Motif obligatoire.'; return; }
    this.actionLoadingId = p.id; this.error = ''; this.feedback = '';
    this.adminService.refuserProjet(p.id, motif).subscribe({
      next: () => { this.projets = this.projets.filter(x => x.id !== p.id); this.feedback = `Projet « ${p.titre} » refusé.`; this.actionLoadingId = null; },
      error: (err) => { this.error = err.message || 'Erreur refus'; this.actionLoadingId = null; }
    });
  }

  validerBesoin(b: Besoin): void {
    this.actionLoadingId = b.id; this.error = ''; this.feedback = '';
    this.adminService.validerBesoin(b.id).subscribe({
      next: () => { this.besoins = this.besoins.filter(x => x.id !== b.id); this.feedback = `Besoin « ${b.titre} » vérifié et ouvert.`; this.actionLoadingId = null; },
      error: (err) => { this.error = err.message || 'Erreur validation'; this.actionLoadingId = null; }
    });
  }

  refuserBesoin(b: Besoin): void {
    const motif = (this.motifsBesoin[b.id] || '').trim();
    if (!motif) { this.error = 'Motif obligatoire.'; return; }
    this.actionLoadingId = b.id; this.error = ''; this.feedback = '';
    this.adminService.refuserBesoin(b.id, motif).subscribe({
      next: () => { this.besoins = this.besoins.filter(x => x.id !== b.id); this.feedback = `Besoin « ${b.titre} » refusé.`; this.actionLoadingId = null; },
      error: (err) => { this.error = err.message || 'Erreur refus'; this.actionLoadingId = null; }
    });
  }

  logout(): void { this.auth.logout(); this.router.navigate(['/admin/login']); }
}
TS

echo "==> 11. Build Angular de vérification..."
(cd frontend && npm run build)

echo ""
echo "==> Refonte UI terminée avec succès."
echo "    Relance le backend puis le frontend (npm start -- --host 0.0.0.0) et ouvre http://localhost:4200"
