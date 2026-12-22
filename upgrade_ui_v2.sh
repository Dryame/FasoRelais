#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
FE="frontend/src/app"

echo "==> 1. Mise à jour de index.html (police Outfit + Inter)"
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
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&family=Outfit:wght@600;700;800&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
</head>
<body>
  <app-root></app-root>
</body>
</html>
HTML

echo "==> 2. Nouveau design system CSS (navbar, footer compact, domaines, besoins, catalogue 6/page)"
cat << 'CSS' > frontend/src/styles.css
:root {
  --fr-primary: #0b3b3c;
  --fr-primary-light: #115e59;
  --fr-accent: #0d9488;
  --fr-accent-soft: #ccfbf1;
  --fr-bg: #f3f6f8;
  --fr-surface: #ffffff;
  --fr-border: #e2e8f0;
  --fr-text: #0f172a;
  --fr-muted: #64748b;
  --fr-radius: 14px;
  --fr-shadow: 0 4px 18px rgba(15, 23, 42, 0.06);
}

* { box-sizing: border-box; }

body {
  font-family: 'Inter', system-ui, -apple-system, sans-serif;
  background-color: var(--fr-bg);
  color: var(--fr-text);
  margin: 0;
  min-height: 100vh;
  display: flex;
  flex-direction: column;
  -webkit-font-smoothing: antialiased;
}

h1, h2, h3, h4, h5, .font-heading {
  font-family: 'Outfit', 'Inter', sans-serif;
  letter-spacing: -0.02em;
}

app-root {
  display: flex;
  flex-direction: column;
  min-height: 100vh;
}

main { flex: 1; }

.page-wrap {
  max-width: 1140px;
  margin: 0 auto;
  padding: 1.35rem 1rem 2.5rem;
}

/* ================= NAVBAR ================= */
.fr-navbar {
  background: rgba(255, 255, 255, 0.96);
  backdrop-filter: blur(8px);
  border-bottom: 1px solid var(--fr-border);
  position: sticky;
  top: 0;
  z-index: 1030;
}

.fr-navbar-inner {
  max-width: 1140px;
  margin: 0 auto;
  padding: 0.65rem 1rem;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.75rem;
}

.fr-brand {
  display: inline-flex;
  align-items: center;
  gap: 0.6rem;
  text-decoration: none;
  color: var(--fr-primary);
  font-family: 'Outfit', sans-serif;
  font-weight: 800;
  font-size: 1.15rem;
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
  font-size: 1.05rem;
}

.fr-brand-sub {
  display: block;
  font-family: 'Inter', sans-serif;
  font-size: 0.65rem;
  font-weight: 500;
  color: var(--fr-muted);
  letter-spacing: 0.02em;
}

.fr-nav-links {
  display: flex;
  align-items: center;
  gap: 0.2rem;
}

.fr-nav-link {
  display: inline-flex;
  align-items: center;
  gap: 0.35rem;
  color: #475569;
  font-weight: 500;
  font-size: 0.88rem;
  padding: 0.45rem 0.75rem;
  border-radius: 8px;
  text-decoration: none;
  transition: all 0.15s ease;
}
.fr-nav-link:hover { color: var(--fr-primary); background: #f0fdfa; }
.fr-nav-link.active { color: var(--fr-primary); background: var(--fr-accent-soft); font-weight: 600; }

.fr-nav-actions {
  display: flex;
  align-items: center;
  gap: 0.45rem;
}

@media (max-width: 991.98px) {
  .fr-nav-links-desktop { display: none !important; }
}

.fr-mobile-bar {
  border-top: 1px solid var(--fr-border);
  background: #fff;
  display: flex;
  justify-content: space-around;
  padding: 0.3rem 0.4rem;
}
.fr-mobile-bar a {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.12rem;
  font-size: 0.7rem;
  font-weight: 500;
  color: #64748b;
  text-decoration: none;
  padding: 0.3rem 0.55rem;
  border-radius: 8px;
}
.fr-mobile-bar a i { font-size: 1.05rem; }
.fr-mobile-bar a.active { color: var(--fr-primary); background: #f0fdfa; font-weight: 600; }

/* ================= CARDS & SECTIONS ================= */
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
  box-shadow: 0 10px 24px rgba(15, 23, 42, 0.09);
}

.fr-hero {
  background: radial-gradient(circle at top right, #115e59 0%, #0b3b3c 60%, #072627 100%);
  color: #fff;
  border-radius: 18px;
  padding: 1.85rem 1.5rem;
  box-shadow: 0 10px 26px rgba(11, 59, 60, 0.22);
}

.fr-hero-search {
  background: #fff;
  border-radius: 10px;
  padding: 0.3rem;
  display: flex;
  gap: 0.3rem;
}
.fr-hero-search input {
  border: 0;
  box-shadow: none !important;
  font-size: 0.92rem;
}

.fr-section-header {
  display: flex;
  justify-content: space-between;
  align-items: end;
  gap: 0.5rem;
  margin-bottom: 0.9rem;
}
.fr-section-title {
  font-family: 'Outfit', sans-serif;
  font-weight: 700;
  font-size: 1.15rem;
  margin: 0;
  color: var(--fr-text);
}
.fr-section-sub {
  font-size: 0.82rem;
  color: var(--fr-muted);
  margin: 0;
}

/* Badges */
.fr-badge {
  display: inline-flex;
  align-items: center;
  gap: 0.25rem;
  font-size: 0.7rem;
  font-weight: 600;
  padding: 0.2rem 0.55rem;
  border-radius: 999px;
}
.fr-badge-primary { background: #e0f2fe; color: #0369a1; }
.fr-badge-success { background: #dcfce7; color: #15803d; }
.fr-badge-warning { background: #fef3c7; color: #b45309; }
.fr-badge-neutral { background: #f1f5f9; color: #334155; }
.fr-badge-standard { background: #dcfce7; color: #166534; }
.fr-badge-intermediaire { background: #fef3c7; color: #92400e; }
.fr-badge-avance { background: #fee2e2; color: #991b1b; }

/* KPI compact */
.fr-kpi-icon {
  width: 40px;
  height: 40px;
  border-radius: 10px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-size: 1.15rem;
  flex-shrink: 0;
}

/* Domaines critiques */
.fr-domain-card {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 0.85rem 0.95rem;
  border-radius: 12px;
  background: #fff;
  border: 1px solid var(--fr-border);
  text-decoration: none;
  color: var(--fr-text);
  transition: all 0.16s ease;
  height: 100%;
}
.fr-domain-card:hover {
  border-color: var(--fr-accent);
  background: #f0fdfa;
  transform: translateY(-2px);
}
.fr-domain-icon {
  width: 38px;
  height: 38px;
  border-radius: 10px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-size: 1.05rem;
  flex-shrink: 0;
}
.fr-domain-name {
  font-weight: 600;
  font-size: 0.88rem;
  line-height: 1.25;
}
.fr-domain-count {
  font-size: 0.75rem;
  color: var(--fr-muted);
}

/* ================= CATALOGUE CARTES FOND IMAGE ================= */
.project-bg-card {
  position: relative;
  min-height: 245px;
  background-size: cover;
  background-position: center;
  border: none;
  border-radius: 14px;
  color: #ffffff;
  overflow: hidden;
  box-shadow: 0 6px 18px rgba(15, 23, 42, 0.14);
  transition: transform 0.2s ease, box-shadow 0.2s ease;
  display: flex;
  flex-direction: column;
  padding: 1rem 1.05rem;
}
.project-bg-card:hover {
  transform: translateY(-3px);
  box-shadow: 0 12px 26px rgba(15, 23, 42, 0.22);
}
.project-bg-card .card-top-meta {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 0.35rem;
  margin-bottom: 0.55rem;
}
.project-bg-card .card-title-simple {
  font-family: 'Outfit', sans-serif;
  font-size: 0.96rem;
  font-weight: 700;
  line-height: 1.3;
  margin-bottom: 0.35rem;
  color: #fff;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.project-bg-card .card-desc-simple {
  font-size: 0.79rem;
  line-height: 1.42;
  color: rgba(255, 255, 255, 0.84);
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
  margin-bottom: 0.65rem;
}
.project-bg-card .card-footer-simple {
  margin-top: auto;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.4rem;
  padding-top: 0.55rem;
  border-top: 1px solid rgba(255, 255, 255, 0.16);
}
.project-bg-card .card-sub {
  font-size: 0.72rem;
  color: rgba(255, 255, 255, 0.78);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

/* ================= BESOINS : CARTE STRUCTURÉE ================= */
.need-card {
  border-left: 4px solid var(--fr-accent);
  padding: 1rem 1.15rem;
}
.need-problem-box {
  background: #f8fafc;
  border: 1px solid #e2e8f0;
  border-radius: 10px;
  padding: 0.7rem 0.85rem;
  font-size: 0.86rem;
  color: #334155;
  line-height: 1.5;
}
.need-meta-item {
  font-size: 0.8rem;
  color: #475569;
}
.need-meta-item strong { color: #0f172a; }

/* Formulaires */
.form-label {
  font-weight: 600;
  font-size: 0.84rem;
  color: #1e293b;
  margin-bottom: 0.3rem;
}
.form-control, .form-select {
  border-radius: 9px;
  border-color: #cbd5e1;
  padding: 0.52rem 0.78rem;
  font-size: 0.92rem;
}
.form-control:focus, .form-select:focus {
  border-color: var(--fr-accent);
  box-shadow: 0 0 0 3px rgba(13, 148, 136, 0.14);
}

.fr-section-badge {
  width: 26px;
  height: 26px;
  border-radius: 7px;
  background: var(--fr-primary);
  color: #fff;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-weight: 700;
  font-size: 0.8rem;
  flex-shrink: 0;
}

.fr-upload-box {
  border: 2px dashed #94a3b8;
  border-radius: 12px;
  padding: 1.15rem;
  text-align: center;
  background: #f8fafc;
}
.fr-pills .nav-link {
  border-radius: 9px;
  font-weight: 600;
  font-size: 0.88rem;
  color: #475569;
  padding: 0.55rem 0.95rem;
}
.fr-pills .nav-link.active {
  background: var(--fr-primary) !important;
  color: #fff !important;
}

.text-clamp-3 {
  display: -webkit-box;
  -webkit-line-clamp: 3;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.fr-meta-box {
  background: #f8fafc;
  border: 1px solid #e2e8f0;
  border-radius: 10px;
  padding: 0.6rem 0.75rem;
  font-size: 0.84rem;
}

/* ================= FOOTER COMPACT ================= */
.fr-footer {
  background: #082425;
  color: #cbd5e1;
  margin-top: auto;
  font-size: 0.85rem;
}
.fr-footer a {
  color: #94a3b8;
  text-decoration: none;
}
.fr-footer a:hover { color: #fff; }
CSS

echo "==> 3. App Shell : Navbar redesignée + Footer allégé"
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
    <nav class="fr-navbar">
      <div class="fr-navbar-inner">
        <a class="fr-brand" routerLink="/">
          <span class="fr-brand-mark"><i class="bi bi-diagram-3-fill"></i></span>
          <span>
            FasoRelais
            <span class="fr-brand-sub">Burkina Faso · PFE / PFA</span>
          </span>
        </a>

        <div class="fr-nav-links fr-nav-links-desktop">
          <a class="fr-nav-link" routerLink="/" routerLinkActive="active" [routerLinkActiveOptions]="{ exact: true }">
            <i class="bi bi-house"></i>Accueil
          </a>
          <a class="fr-nav-link" routerLink="/catalogue" routerLinkActive="active">
            <i class="bi bi-grid"></i>Catalogue
          </a>
          <a class="fr-nav-link" routerLink="/besoins" routerLinkActive="active">
            <i class="bi bi-briefcase"></i>Besoins
          </a>
          <a class="fr-nav-link" routerLink="/depot" routerLinkActive="active">
            <i class="bi bi-cloud-arrow-up"></i>Déposer
          </a>
          <a class="fr-nav-link" routerLink="/informations" routerLinkActive="active">
            <i class="bi bi-info-circle"></i>À propos
          </a>
        </div>

        <div class="fr-nav-actions">
          <ng-container *ngIf="!auth.isLoggedIn()">
            <a class="btn btn-sm btn-outline-secondary" routerLink="/admin/login" title="Espace administration">
              <i class="bi bi-shield-lock me-1"></i><span class="d-none d-sm-inline">Admin</span>
            </a>
            <a class="btn btn-sm btn-primary fw-semibold" routerLink="/depot">
              <i class="bi bi-plus-lg me-1"></i>Déposer
            </a>
          </ng-container>
          <ng-container *ngIf="auth.isLoggedIn()">
            <a class="btn btn-sm btn-outline-primary" routerLink="/admin">
              <i class="bi bi-speedometer2 me-1"></i>Admin
            </a>
            <button class="btn btn-sm btn-outline-danger" (click)="logout()" title="Déconnexion">
              <i class="bi bi-box-arrow-right"></i>
            </button>
          </ng-container>
        </div>
      </div>

      <div class="fr-mobile-bar d-lg-none">
        <a routerLink="/" routerLinkActive="active" [routerLinkActiveOptions]="{ exact: true }">
          <i class="bi bi-house"></i><span>Accueil</span>
        </a>
        <a routerLink="/catalogue" routerLinkActive="active">
          <i class="bi bi-grid"></i><span>Catalogue</span>
        </a>
        <a routerLink="/besoins" routerLinkActive="active">
          <i class="bi bi-briefcase"></i><span>Besoins</span>
        </a>
        <a routerLink="/depot" routerLinkActive="active">
          <i class="bi bi-cloud-arrow-up"></i><span>Déposer</span>
        </a>
      </div>
    </nav>

    <main>
      <router-outlet />
    </main>

    <!-- Footer compact -->
    <footer class="fr-footer py-3">
      <div class="container">
        <div class="row g-3 align-items-center pb-3 border-bottom border-secondary border-opacity-25">
          <div class="col-12 col-md-5">
            <div class="fw-bold text-white font-heading mb-1">FasoRelais</div>
            <div class="small text-secondary">
              Plateforme des projets PFE, PFA et besoins du terrain au Burkina Faso.
            </div>
          </div>
          <div class="col-6 col-md-3">
            <div class="d-grid gap-1">
              <a routerLink="/catalogue">Catalogue</a>
              <a routerLink="/besoins">Besoins du terrain</a>
              <a routerLink="/depot">Déposer un projet</a>
            </div>
          </div>
          <div class="col-6 col-md-4 text-md-end">
            <div class="text-white fw-semibold">Yameogo Idrissa</div>
            <div class="small">
              <a href="tel:05818959">05818959</a> ·
              <a href="mailto:yamidrissa&#64;epo.gov.bf">yamidrissa&#64;epo.gov.bf</a>
            </div>
          </div>
        </div>
        <div class="d-flex flex-wrap justify-content-between align-items-center pt-2 small text-secondary">
          <span>&copy; {{ annee }} FasoRelais — Conçu par Yameogo Idrissa</span>
          <span>Données personnelles : CIL Burkina Faso</span>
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

echo "==> 4. Accueil subdivisé par sections + Domaines critiques"
cat << 'TS' > "$FE/features/accueil/accueil.component.ts"
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router, RouterLink } from '@angular/router';
import { AccueilService } from '../../core/services/accueil.service';
import { AccueilResponse } from '../../core/models/accueil.model';
import { WhatsappUtil } from '../../shared/utils/whatsapp.util';

interface DomainCard {
  name: string;
  icon: string;
  colorBg: string;
  colorFg: string;
  slug: string;
}

@Component({
  selector: 'app-accueil',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  template: `
    <div class="page-wrap">
      <!-- SECTION 1 : HERO + RECHERCHE -->
      <section class="fr-hero mb-4">
        <div class="row align-items-center g-3">
          <div class="col-12 col-lg-7">
            <span class="fr-badge mb-2" style="background:rgba(255,255,255,0.16);color:#fff;">
              <i class="bi bi-geo-alt-fill"></i> Burkina Faso · PFE / PFA / Recherche
            </span>
            <h1 class="h2 fw-bold mb-2">Un besoin réel, un projet étudiant, une solution utile.</h1>
            <p class="mb-0 opacity-75 small">
              Explorez les projets validés, découvrez les domaines critiques et consultez les besoins terrain.
            </p>
          </div>
          <div class="col-12 col-lg-5">
            <form class="fr-hero-search" (ngSubmit)="rechercher()">
              <input class="form-control" name="q" [(ngModel)]="q" placeholder="Rechercher un projet, IA, réseau, web..." />
              <button class="btn btn-primary px-3" type="submit"><i class="bi bi-search"></i></button>
            </form>
          </div>
        </div>
      </section>

      <div *ngIf="loading" class="alert alert-light border text-center py-2">Chargement...</div>
      <div *ngIf="error" class="alert alert-danger py-2">{{ error }}</div>

      <ng-container *ngIf="data">
        <!-- SECTION 2 : INDICATEURS -->
        <section class="row g-2 g-md-3 mb-4">
          <div class="col-6 col-lg-3">
            <div class="fr-card p-3 h-100 d-flex align-items-center gap-2">
              <div class="fr-kpi-icon" style="background:#e0f2fe;color:#0369a1;"><i class="bi bi-journal-richtext"></i></div>
              <div>
                <div class="fs-4 fw-bold lh-1 font-heading">{{ data.projetsPublies }}</div>
                <div class="small text-secondary">Projets publiés</div>
              </div>
            </div>
          </div>
          <div class="col-6 col-lg-3">
            <div class="fr-card p-3 h-100 d-flex align-items-center gap-2">
              <div class="fr-kpi-icon" style="background:#dcfce7;color:#15803d;"><i class="bi bi-briefcase"></i></div>
              <div>
                <div class="fs-4 fw-bold lh-1 font-heading">{{ data.besoinsOuverts }}</div>
                <div class="small text-secondary">Besoins ouverts</div>
              </div>
            </div>
          </div>
          <div class="col-6 col-lg-3">
            <div class="fr-card p-3 h-100 d-flex align-items-center gap-2">
              <div class="fr-kpi-icon" style="background:#fef3c7;color:#b45309;"><i class="bi bi-layers"></i></div>
              <div>
                <div class="fs-5 fw-bold lh-1 font-heading">5 domaines</div>
                <div class="small text-secondary">Prioritaires</div>
              </div>
            </div>
          </div>
          <div class="col-6 col-lg-3">
            <div class="fr-card p-3 h-100 d-flex align-items-center gap-2">
              <div class="fr-kpi-icon" style="background:#f1f5f9;color:#0b3b3c;"><i class="bi bi-patch-check"></i></div>
              <div>
                <div class="fs-5 fw-bold lh-1 font-heading">100 %</div>
                <div class="small text-secondary">Vérifiés</div>
              </div>
            </div>
          </div>
        </section>

        <!-- SECTION 3 : DOMAINES CRITIQUES -->
        <section class="mb-4">
          <div class="fr-section-header">
            <div>
              <h2 class="fr-section-title">Domaines critiques</h2>
              <p class="fr-section-sub">Filtrez rapidement le catalogue par spécialité</p>
            </div>
            <a routerLink="/catalogue" class="small text-decoration-none fw-semibold">Tout voir</a>
          </div>
          <div class="row g-2 g-md-3">
            <div class="col-12 col-sm-6 col-lg-4" *ngFor="let d of domaines">
              <a class="fr-domain-card" [routerLink]="['/catalogue']" [queryParams]="{ domaine: d.slug }">
                <span class="fr-domain-icon" [style.background]="d.colorBg" [style.color]="d.colorFg">
                  <i class="bi" [ngClass]="d.icon"></i>
                </span>
                <div>
                  <div class="fr-domain-name">{{ d.name }}</div>
                  <div class="fr-domain-count">Voir les projets liés</div>
                </div>
              </a>
            </div>
            <div class="col-12 col-sm-6 col-lg-4">
              <a class="fr-domain-card" [routerLink]="['/catalogue']" [queryParams]="{ domaine: 'Réseaux & Systèmes' }">
                <span class="fr-domain-icon" style="background:#e0f2fe;color:#0369a1;"><i class="bi bi-hdd-network"></i></span>
                <div>
                  <div class="fr-domain-name">Réseaux & Systèmes</div>
                  <div class="fr-domain-count">Voir les projets liés</div>
                </div>
              </a>
            </div>
          </div>
        </section>

        <!-- SECTION 4 : DERNIERS PROJETS (3 max) -->
        <section class="mb-4">
          <div class="fr-section-header">
            <div>
              <h2 class="fr-section-title">Derniers projets publiés</h2>
              <p class="fr-section-sub">Sélection récente validée par l’administration</p>
            </div>
            <a routerLink="/catalogue" class="btn btn-sm btn-outline-primary">Catalogue complet</a>
          </div>

          <div *ngIf="data.derniersProjets.length === 0" class="fr-card p-4 text-center text-secondary small">
            Aucun projet publié pour le moment.
          </div>

          <div class="row g-3">
            <div class="col-12 col-md-6 col-lg-4" *ngFor="let p of data.derniersProjets.slice(0, 3)">
              <article class="project-bg-card h-100"
                       [style.background-image]="'linear-gradient(180deg, rgba(8,36,37,0.32) 0%, rgba(8,36,37,0.88) 76%), url(' + (p.imageCouverture || '/assets/projets/default.svg') + ')'">
                <div class="card-top-meta">
                  <span class="fr-badge fr-badge-primary">{{ p.type }}</span>
                  <span class="fr-badge" [ngClass]="complexityBadge(p.niveauComplexite)" *ngIf="p.niveauComplexite">
                    {{ p.niveauComplexite }}
                  </span>
                </div>
                <h3 class="card-title-simple">{{ p.titre }}</h3>
                <p class="card-desc-simple">{{ shortDesc(p.resume) }}</p>
                <div class="card-footer-simple">
                  <span class="card-sub">{{ p.domaine || p.auteurNom }}</span>
                  <a [routerLink]="['/projets', p.id]" class="btn btn-sm btn-light py-1 px-2 fw-semibold">Voir</a>
                </div>
              </article>
            </div>
          </div>
        </section>

        <!-- SECTION 5 : BESOINS RÉCENTS (3 max) -->
        <section class="mb-4">
          <div class="fr-section-header">
            <div>
              <h2 class="fr-section-title">Besoins du terrain</h2>
              <p class="fr-section-sub">Problèmes réels vérifiés ouverts aux étudiants</p>
            </div>
            <a routerLink="/besoins" class="btn btn-sm btn-outline-primary">Tous les besoins</a>
          </div>

          <div *ngIf="data.besoinsRecents.length === 0" class="fr-card p-4 text-center text-secondary small">
            Aucun besoin ouvert actuellement.
          </div>

          <div class="row g-3">
            <div class="col-12 col-lg-4" *ngFor="let b of data.besoinsRecents.slice(0, 3)">
              <div class="fr-card fr-card-hover need-card h-100 d-flex flex-column">
                <div class="d-flex justify-content-between align-items-center mb-1">
                  <span class="fr-badge fr-badge-success">Vérifié</span>
                  <span class="small text-secondary" *ngIf="b.lieu"><i class="bi bi-geo-alt me-1"></i>{{ b.lieu }}</span>
                </div>
                <h3 class="h6 fw-bold font-heading mb-1">{{ b.titre }}</h3>
                <div class="small text-secondary mb-2" *ngIf="b.structureNom">{{ b.structureNom }}</div>
                <p class="small text-secondary text-clamp-3 mb-3">{{ b.probleme }}</p>
                <div class="mt-auto d-flex justify-content-between align-items-center">
                  <a routerLink="/besoins" class="btn btn-sm btn-outline-primary py-1">Détails</a>
                  <code class="small text-secondary" *ngIf="b.codeSuivi">{{ b.codeSuivi }}</code>
                </div>
              </div>
            </div>
          </div>
        </section>

        <!-- SECTION 6 : PROCESSUS -->
        <section class="fr-card p-3 p-md-4">
          <div class="row g-3 align-items-center">
            <div class="col-12 col-md-4">
              <h2 class="fr-section-title mb-1">Comment ça marche ?</h2>
              <p class="fr-section-sub mb-0">Un circuit simple, traçable et validé par l’administration.</p>
            </div>
            <div class="col-12 col-md-8">
              <div class="row g-2">
                <div class="col-6 col-lg-3">
                  <div class="fr-meta-box h-100">
                    <div class="fw-bold mb-1"><span class="fr-section-badge me-1">1</span>Collecte</div>
                    <div class="small text-secondary">Besoins terrain</div>
                  </div>
                </div>
                <div class="col-6 col-lg-3">
                  <div class="fr-meta-box h-100">
                    <div class="fw-bold mb-1"><span class="fr-section-badge me-1">2</span>Vérification</div>
                    <div class="small text-secondary">Validation admin</div>
                  </div>
                </div>
                <div class="col-6 col-lg-3">
                  <div class="fr-meta-box h-100">
                    <div class="fw-bold mb-1"><span class="fr-section-badge me-1">3</span>Projet</div>
                    <div class="small text-secondary">PDF déposé</div>
                  </div>
                </div>
                <div class="col-6 col-lg-3">
                  <div class="fr-meta-box h-100">
                    <div class="fw-bold mb-1"><span class="fr-section-badge me-1">4</span>Publication</div>
                    <div class="small text-secondary">Visible & partageable</div>
                  </div>
                </div>
              </div>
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

  domaines: DomainCard[] = [
    { name: 'Data Science & IA', icon: 'bi-cpu', colorBg: '#e0f2fe', colorFg: '#0369a1', slug: 'Data Science & IA' },
    { name: 'Cybersécurité & Blockchain', icon: 'bi-shield-lock', colorBg: '#fee2e2', colorFg: '#b91c1c', slug: 'Cybersécurité & Blockchain' },
    { name: 'IoT & Systèmes Embarqués', icon: 'bi-router', colorBg: '#dcfce7', colorFg: '#15803d', slug: 'IoT & Embarqué' },
    { name: 'Développement Web & Mobile', icon: 'bi-phone', colorBg: '#ede9fe', colorFg: '#6d28d9', slug: 'Développement Web & Mobile' }
  ];

  constructor(private accueilService: AccueilService, private router: Router) {}

  ngOnInit(): void {
    this.accueilService.charger().subscribe({
      next: (res) => { this.data = res; this.loading = false; },
      error: (err) => { this.error = err.message || 'Erreur chargement accueil'; this.loading = false; }
    });
  }

  rechercher(): void {
    this.router.navigate(['/catalogue'], { queryParams: this.q.trim() ? { q: this.q.trim() } : {} });
  }

  shortDesc(resume?: string | null): string {
    if (!resume) return 'Projet académique validé.';
    return resume.split('|')[0].trim();
  }

  complexityBadge(niveau?: string | null): string {
    switch ((niveau || '').toUpperCase()) {
      case 'STANDARD': return 'fr-badge-standard';
      case 'AVANCE': return 'fr-badge-avance';
      default: return 'fr-badge-intermediaire';
    }
  }
}
TS

echo "==> 5. Catalogue : 6 projets par page + filtres domaines critiques + complexité"
cat << 'TS' > "$FE/features/catalogue/catalogue.component.ts"
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { ProjetService } from '../../core/services/projet.service';
import { Projet } from '../../core/models/projet.model';
import { WhatsappUtil } from '../../shared/utils/whatsapp.util';

@Component({
  selector: 'app-catalogue',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  template: `
    <div class="page-wrap">
      <div class="fr-section-header mb-3">
        <div>
          <h1 class="fr-section-title">Catalogue des projets</h1>
          <p class="fr-section-sub">6 projets par page · PFE, PFA et sujets 2026</p>
        </div>
        <a routerLink="/depot" class="btn btn-primary btn-sm">
          <i class="bi bi-plus-lg me-1"></i>Déposer
        </a>
      </div>

      <!-- Filtres Domaines -->
      <div class="d-flex flex-wrap gap-1 mb-2">
        <button type="button" class="btn btn-sm"
                [class.btn-primary]="!filtres.domaine"
                [class.btn-outline-secondary]="filtres.domaine"
                (click)="filtrerDomaine('')">Tous les domaines</button>
        <button type="button" class="btn btn-sm"
                [class.btn-primary]="filtres.domaine === 'Data Science & IA'"
                [class.btn-outline-secondary]="filtres.domaine !== 'Data Science & IA'"
                (click)="filtrerDomaine('Data Science & IA')">Data Science & IA</button>
        <button type="button" class="btn btn-sm"
                [class.btn-primary]="filtres.domaine === 'Cybersécurité & Blockchain'"
                [class.btn-outline-secondary]="filtres.domaine !== 'Cybersécurité & Blockchain'"
                (click)="filtrerDomaine('Cybersécurité & Blockchain')">Cybersécurité & Blockchain</button>
        <button type="button" class="btn btn-sm"
                [class.btn-primary]="filtres.domaine === 'IoT & Embarqué'"
                [class.btn-outline-secondary]="filtres.domaine !== 'IoT & Embarqué'"
                (click)="filtrerDomaine('IoT & Embarqué')">IoT & Embarqué</button>
        <button type="button" class="btn btn-sm"
                [class.btn-primary]="filtres.domaine === 'Développement Web & Mobile'"
                [class.btn-outline-secondary]="filtres.domaine !== 'Développement Web & Mobile'"
                (click)="filtrerDomaine('Développement Web & Mobile')">Web & Mobile</button>
        <button type="button" class="btn btn-sm"
                [class.btn-primary]="filtres.domaine === 'Réseaux & Systèmes'"
                [class.btn-outline-secondary]="filtres.domaine !== 'Réseaux & Systèmes'"
                (click)="filtrerDomaine('Réseaux & Systèmes')">Réseaux & Systèmes</button>
      </div>

      <!-- Filtres Complexité -->
      <div class="d-flex flex-wrap align-items-center gap-1 mb-3">
        <span class="small text-secondary me-1">Complexité :</span>
        <button type="button" class="btn btn-sm py-1"
                [class.btn-dark]="!filtres.niveauComplexite"
                [class.btn-outline-secondary]="filtres.niveauComplexite"
                (click)="filtrerNiveau('')">Toutes</button>
        <button type="button" class="btn btn-sm py-1"
                [class.btn-dark]="filtres.niveauComplexite === 'STANDARD'"
                [class.btn-outline-secondary]="filtres.niveauComplexite !== 'STANDARD'"
                (click)="filtrerNiveau('STANDARD')">Standard</button>
        <button type="button" class="btn btn-sm py-1"
                [class.btn-dark]="filtres.niveauComplexite === 'INTERMEDIAIRE'"
                [class.btn-outline-secondary]="filtres.niveauComplexite !== 'INTERMEDIAIRE'"
                (click)="filtrerNiveau('INTERMEDIAIRE')">Intermédiaire</button>
        <button type="button" class="btn btn-sm py-1"
                [class.btn-dark]="filtres.niveauComplexite === 'AVANCE'"
                [class.btn-outline-secondary]="filtres.niveauComplexite !== 'AVANCE'"
                (click)="filtrerNiveau('AVANCE')">Avancé</button>
      </div>

      <!-- Recherche -->
      <div class="fr-card p-2 p-md-3 mb-3">
        <form (ngSubmit)="rechercher()" class="row g-2 align-items-center">
          <div class="col-12 col-md-8">
            <div class="input-group">
              <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
              <input class="form-control" name="q" [(ngModel)]="filtres.q" placeholder="Rechercher (IA, Blockchain, IoT, Web, Réseaux, auteur...)" />
            </div>
          </div>
          <div class="col-6 col-md-2">
            <select class="form-select" name="type" [(ngModel)]="filtres.type">
              <option value="">Tous types</option>
              <option value="PFE">PFE</option>
              <option value="PFA">PFA</option>
              <option value="RECHERCHE">Recherche</option>
            </select>
          </div>
          <div class="col-6 col-md-2 d-flex gap-1">
            <button class="btn btn-primary flex-grow-1" type="submit">OK</button>
            <button class="btn btn-outline-secondary" type="button" (click)="reinitialiser()" title="Réinitialiser">
              <i class="bi bi-arrow-counterclockwise"></i>
            </button>
          </div>
        </form>
      </div>

      <div *ngIf="loading" class="alert alert-light border text-center py-2">Chargement...</div>
      <div *ngIf="error" class="alert alert-danger py-2">{{ error }}</div>

      <div *ngIf="!loading && !error && projets.length === 0" class="fr-card p-4 text-center text-secondary small">
        <i class="bi bi-inbox fs-3 d-block mb-1"></i>Aucun projet trouvé.
      </div>

      <!-- Grille : 6 projets par page -->
      <div class="row g-3">
        <div class="col-12 col-md-6 col-lg-4" *ngFor="let p of projets">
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
                <i class="bi bi-layers me-1"></i>{{ p.domaine || p.auteurNom }}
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

      <div class="d-flex justify-content-between align-items-center mt-3" *ngIf="totalPages > 1">
        <button class="btn btn-sm btn-outline-secondary" [disabled]="page === 0" (click)="changerPage(page - 1)">
          Précédent
        </button>
        <span class="small text-secondary">Page {{ page + 1 }} / {{ totalPages }} ({{ totalElements }} projets)</span>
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
  size = 6; // 6 projets par page
  totalPages = 0;
  totalElements = 0;

  filtres = {
    q: '',
    type: '',
    domaine: '',
    annee: null as number | null,
    ville: '',
    niveauComplexite: ''
  };

  constructor(private projetService: ProjetService, private route: ActivatedRoute) {}

  ngOnInit(): void {
    this.route.queryParamMap.subscribe(params => {
      const q = params.get('q');
      const domaine = params.get('domaine');
      this.filtres.q = q || '';
      this.filtres.domaine = domaine || '';
      this.page = 0;
      this.charger();
    });
  }

  filtrerDomaine(domaine: string): void {
    this.filtres.domaine = domaine;
    this.page = 0;
    this.charger();
  }

  filtrerNiveau(niveau: string): void {
    this.filtres.niveauComplexite = niveau;
    this.page = 0;
    this.charger();
  }

  rechercher(): void { this.page = 0; this.charger(); }

  reinitialiser(): void {
    this.filtres = { q: '', type: '', domaine: '', annee: null, ville: '', niveauComplexite: '' };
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
      ville: this.filtres.ville || undefined,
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

  pdfUrl(id: number): string { return this.projetService.pdfUrl(id); }
}
TS

echo "==> 6. Besoins : nouvelle présentation structurée"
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
TS

echo "==> 7. Vérification du build Angular"
(cd frontend && npm run build)

echo ""
echo "=================================================================="
echo "REFONTE V2 TERMINÉE : police Outfit/Inter, navbar pro, footer allégé,"
echo "accueil subdivisé + domaines critiques, besoins structurés, 6 projets/page."
echo "=================================================================="
