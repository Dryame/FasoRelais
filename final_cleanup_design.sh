#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
echo "==> 1. Migration Flyway V4 : retrait des projets EPO de la table besoin + contact concepteur"

MIG="backend/src/main/resources/db/migration/V4__clean_epo_needs_and_creator.sql"
cat << 'SQL' > "$MIG"
-- ============================================================
-- FasoRelais - Migration V4
-- 1) Retire les 16 thèmes EPO de la table besoin (ils sont dans projet/catalogue)
-- 2) Associe les coordonnées du concepteur / contact aux projets EPO
-- ============================================================

DELETE FROM besoin WHERE code_suivi LIKE 'EPO-2026-%';

UPDATE projet
SET auteur_email = 'yamidrissa&#64;epo.gov.bf',
    auteur_telephone = '05818959',
    consentement_contact = TRUE
WHERE auteur_nom = 'École Polytechnique de Ouagadougou (EPO)';
SQL

echo "==> 2. Application de la migration V4"
(cd backend && mvn -q -DskipTests package)
java -jar backend/target/api-0.0.1-SNAPSHOT.jar --spring.main.web-application-type=none >/dev/null

echo "==> Vérification : besoins restants (sans EPO) vs projets EPO"
PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db -P pager=off \
  -c "SELECT id, code_suivi, LEFT(titre, 55) AS titre FROM besoin ORDER BY id;"
PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db -P pager=off \
  -c "SELECT COUNT(*) AS total_projets_epo FROM projet WHERE auteur_nom = 'École Polytechnique de Ouagadougou (EPO)';"

echo "==> 3. Styles : barre de navigation pro + catalogue simplifié"
cat << 'CSS' > frontend/src/styles.css
:root {
  --fr-primary: #0f3d3e;
  --fr-accent: #0d9488;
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

/* ================= NAVBAR REDESIGN ================= */
.fr-navbar {
  background: rgba(255, 255, 255, 0.95);
  backdrop-filter: blur(10px);
  -webkit-backdrop-filter: blur(10px);
  border-bottom: 1px solid var(--fr-border);
  position: sticky;
  top: 0;
  z-index: 1030;
  box-shadow: 0 2px 12px rgba(15, 23, 42, 0.04);
}

.fr-navbar-inner {
  max-width: 1160px;
  margin: 0 auto;
  padding: 0.75rem 1rem;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 1rem;
}

.fr-brand {
  display: inline-flex;
  align-items: center;
  gap: 0.65rem;
  font-weight: 800;
  font-size: 1.18rem;
  color: var(--fr-primary);
  text-decoration: none;
  letter-spacing: -0.02em;
  flex-shrink: 0;
}

.fr-brand-mark {
  width: 38px;
  height: 38px;
  border-radius: 11px;
  background: linear-gradient(135deg, var(--fr-primary), var(--fr-accent));
  color: #fff;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-size: 1.15rem;
  box-shadow: 0 4px 10px rgba(15, 61, 62, 0.25);
}

.fr-nav-links {
  display: flex;
  align-items: center;
  gap: 0.25rem;
}

.fr-nav-link {
  display: inline-flex;
  align-items: center;
  gap: 0.4rem;
  color: #475569;
  font-weight: 600;
  font-size: 0.9rem;
  padding: 0.5rem 0.85rem;
  border-radius: 10px;
  text-decoration: none;
  transition: all 0.15s ease;
  white-space: nowrap;
}
.fr-nav-link i { font-size: 0.95rem; opacity: 0.8; }
.fr-nav-link:hover {
  color: var(--fr-primary);
  background: #f0fdfa;
}
.fr-nav-link.active {
  color: var(--fr-primary);
  background: #ccfbf1;
}

.fr-nav-actions {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  flex-shrink: 0;
}

@media (max-width: 991.98px) {
  .fr-nav-links-desktop { display: none !important; }
}

.fr-mobile-bar {
  border-top: 1px solid var(--fr-border);
  background: #fff;
  display: flex;
  justify-content: space-around;
  padding: 0.35rem 0.5rem;
}
.fr-mobile-bar a {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.15rem;
  font-size: 0.72rem;
  font-weight: 600;
  color: #64748b;
  text-decoration: none;
  padding: 0.35rem 0.6rem;
  border-radius: 8px;
}
.fr-mobile-bar a i { font-size: 1.1rem; }
.fr-mobile-bar a.active {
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
  font-size: 0.72rem;
  font-weight: 600;
  padding: 0.22rem 0.58rem;
  border-radius: 999px;
  letter-spacing: 0.01em;
}
.fr-badge-primary { background: #e0f2fe; color: #0369a1; }
.fr-badge-success { background: #dcfce7; color: #15803d; }
.fr-badge-warning { background: #fef3c7; color: #b45309; }
.fr-badge-neutral { background: #f1f5f9; color: #334155; }
.fr-badge-danger  { background: #fee2e2; color: #b91c1c; }

.fr-badge-standard { background: #dcfce7; color: #166534; }
.fr-badge-intermediaire { background: #fef3c7; color: #92400e; }
.fr-badge-avance { background: #fee2e2; color: #991b1b; }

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

.fr-section-title {
  font-weight: 800;
  letter-spacing: -0.02em;
  color: var(--fr-text);
}

/* Forms */
.form-label {
  font-weight: 600;
  font-size: 0.86rem;
  color: #1e293b;
  margin-bottom: 0.35rem;
}
.form-control, .form-select {
  border-radius: 10px;
  border-color: #cbd5e1;
  padding: 0.58rem 0.82rem;
  font-size: 0.94rem;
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

.fr-pills .nav-link {
  border-radius: 10px;
  font-weight: 600;
  font-size: 0.92rem;
  color: #475569;
  padding: 0.62rem 1.05rem;
}
.fr-pills .nav-link.active {
  background: var(--fr-primary) !important;
  color: #fff !important;
}

/* ================= CATALOGUE SIMPLIFIÉ ================= */
.project-bg-card {
  position: relative;
  min-height: 270px;
  background-size: cover;
  background-position: center;
  border: none;
  border-radius: 14px;
  color: #ffffff;
  overflow: hidden;
  box-shadow: 0 6px 20px rgba(15, 23, 42, 0.14);
  transition: transform 0.2s ease, box-shadow 0.2s ease;
  display: flex;
  flex-direction: column;
  padding: 1.1rem 1.2rem;
}
.project-bg-card:hover {
  transform: translateY(-3px);
  box-shadow: 0 14px 30px rgba(15, 23, 42, 0.22);
}
.project-bg-card .card-top-meta {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 0.65rem;
}
.project-bg-card .card-title-simple {
  font-size: 1rem;
  font-weight: 700;
  line-height: 1.32;
  margin-bottom: 0.4rem;
  color: #fff;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.project-bg-card .card-desc-simple {
  font-size: 0.82rem;
  line-height: 1.45;
  color: rgba(255, 255, 255, 0.84);
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
  margin-bottom: 0.75rem;
}
.project-bg-card .card-footer-simple {
  margin-top: auto;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.5rem;
  padding-top: 0.65rem;
  border-top: 1px solid rgba(255, 255, 255, 0.16);
}
.project-bg-card .card-sub {
  font-size: 0.75rem;
  color: rgba(255, 255, 255, 0.72);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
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
  font-size: 0.88rem;
}
.fr-footer a:hover { color: #fff; }
.fr-footer h6 {
  color: #fff;
  font-weight: 700;
  font-size: 0.85rem;
  text-transform: uppercase;
  letter-spacing: 0.05em;
  margin-bottom: 0.8rem;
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
  padding: 0.65rem 0.8rem;
  font-size: 0.85rem;
}
CSS

echo "==> 4. App Shell : nouvelle barre de navigation + crédit concepteur dans le footer"
cat << 'TS' > frontend/src/app/app.component.ts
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
        <!-- Marque -->
        <a class="fr-brand" routerLink="/">
          <span class="fr-brand-mark"><i class="bi bi-diagram-3-fill"></i></span>
          <span>FasoRelais</span>
        </a>

        <!-- Liens desktop -->
        <div class="fr-nav-links fr-nav-links-desktop">
          <a class="fr-nav-link" routerLink="/catalogue" routerLinkActive="active">
            <i class="bi bi-grid"></i>Catalogue
          </a>
          <a class="fr-nav-link" routerLink="/besoins" routerLinkActive="active">
            <i class="bi bi-briefcase"></i>Besoins du terrain
          </a>
          <a class="fr-nav-link" routerLink="/depot" routerLinkActive="active">
            <i class="bi bi-cloud-arrow-up"></i>Déposer
          </a>
          <a class="fr-nav-link" routerLink="/informations" routerLinkActive="active">
            <i class="bi bi-info-circle"></i>À propos
          </a>
        </div>

        <!-- Actions droite -->
        <div class="fr-nav-actions">
          <ng-container *ngIf="!auth.isLoggedIn()">
            <a class="btn btn-sm btn-outline-secondary" routerLink="/admin/login" title="Administration">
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

      <!-- Barre mobile -->
      <div class="fr-mobile-bar d-lg-none">
        <a routerLink="/catalogue" routerLinkActive="active">
          <i class="bi bi-grid"></i><span>Catalogue</span>
        </a>
        <a routerLink="/besoins" routerLinkActive="active">
          <i class="bi bi-briefcase"></i><span>Besoins</span>
        </a>
        <a routerLink="/depot" routerLinkActive="active">
          <i class="bi bi-cloud-arrow-up"></i><span>Déposer</span>
        </a>
        <a routerLink="/informations" routerLinkActive="active">
          <i class="bi bi-info-circle"></i><span>Infos</span>
        </a>
      </div>
    </nav>

    <main>
      <router-outlet />
    </main>

    <!-- Pied de page -->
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
            <div class="d-flex flex-wrap gap-2">
              <span class="fr-badge fr-badge-neutral"><i class="bi bi-shield-check"></i> Validation humaine</span>
              <span class="fr-badge fr-badge-neutral"><i class="bi bi-phone"></i> Mobile-first</span>
            </div>
          </div>

          <div class="col-6 col-md-3 col-lg-2">
            <h6>Plateforme</h6>
            <ul class="list-unstyled d-grid gap-2 mb-0">
              <li><a routerLink="/catalogue">Catalogue PFE / PFA</a></li>
              <li><a routerLink="/besoins">Besoins du terrain</a></li>
              <li><a routerLink="/depot">Déposer un projet</a></li>
              <li><a routerLink="/depot">Proposer un besoin</a></li>
            </ul>
          </div>

          <div class="col-6 col-md-3 col-lg-3">
            <h6>Institution & Terrain</h6>
            <ul class="list-unstyled d-grid gap-2 mb-0">
              <li><a routerLink="/catalogue">Projets tutorés EPO</a></li>
              <li><a routerLink="/informations">Règles de confiance</a></li>
              <li><a routerLink="/informations">FAQ étudiants</a></li>
              <li><a routerLink="/admin/login">Espace administrateur</a></li>
            </ul>
          </div>

          <div class="col-12 col-md-6 col-lg-3">
            <h6>Concepteur & Contact</h6>
            <ul class="list-unstyled d-grid gap-2 mb-0 small">
              <li><i class="bi bi-person-badge me-2"></i><strong>Yameogo Idrissa</strong> — Concepteur</li>
              <li><i class="bi bi-telephone me-2"></i><a href="tel:05818959">05818959</a></li>
              <li><i class="bi bi-envelope me-2"></i><a href="mailto:yamidrissa&#64;epo.gov.bf">yamidrissa&#64;epo.gov.bf</a></li>
              <li><i class="bi bi-geo-alt me-2"></i>Ouagadougou, Burkina Faso</li>
            </ul>
          </div>
        </div>

        <hr class="border-secondary my-4 opacity-25">

        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 small text-secondary">
          <span>Conçu et développé par <strong>Yameogo Idrissa</strong> · 05818959 · yamidrissa&#64;epo.gov.bf</span>
          <span>&copy; {{ annee }} FasoRelais — MVP 1.0</span>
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

echo "==> 5. Catalogue simplifié (avec image d'arrière-plan conservée)"
cat << 'TS' > frontend/src/app/features/catalogue/catalogue.component.ts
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
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
          <h1 class="h4 fr-section-title mb-0">Catalogue des projets</h1>
          <p class="small text-secondary mb-0">
            PFE, PFA, recherche et sujets tutorés EPO — classés par niveau de complexité
          </p>
        </div>
        <a routerLink="/depot" class="btn btn-primary btn-sm">
          <i class="bi bi-plus-lg me-1"></i>Déposer
        </a>
      </div>

      <!-- Filtres par complexité -->
      <div class="d-flex flex-wrap align-items-center gap-2 mb-3">
        <button type="button" class="btn btn-sm"
                [class.btn-primary]="!filtres.niveauComplexite"
                [class.btn-outline-secondary]="filtres.niveauComplexite"
                (click)="filtrerNiveau('')">Tous</button>
        <button type="button" class="btn btn-sm"
                [class.btn-primary]="filtres.niveauComplexite === 'STANDARD'"
                [class.btn-outline-secondary]="filtres.niveauComplexite !== 'STANDARD'"
                (click)="filtrerNiveau('STANDARD')">Standard</button>
        <button type="button" class="btn btn-sm"
                [class.btn-primary]="filtres.niveauComplexite === 'INTERMEDIAIRE'"
                [class.btn-outline-secondary]="filtres.niveauComplexite !== 'INTERMEDIAIRE'"
                (click)="filtrerNiveau('INTERMEDIAIRE')">Intermédiaire</button>
        <button type="button" class="btn btn-sm"
                [class.btn-primary]="filtres.niveauComplexite === 'AVANCE'"
                [class.btn-outline-secondary]="filtres.niveauComplexite !== 'AVANCE'"
                (click)="filtrerNiveau('AVANCE')">Avancé</button>
      </div>

      <!-- Recherche simplifiée -->
      <div class="fr-card p-3 mb-4">
        <form (ngSubmit)="rechercher()" class="row g-2 align-items-center">
          <div class="col-12 col-md-7">
            <div class="input-group">
              <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
              <input class="form-control" name="q" [(ngModel)]="filtres.q" placeholder="Rechercher (EPO, Ansible, DNS, PFE, domaine...)" />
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
          <div class="col-6 col-md-3 d-flex gap-2">
            <button class="btn btn-primary flex-grow-1" type="submit">Filtrer</button>
            <button class="btn btn-outline-secondary" type="button" (click)="reinitialiser()" title="Réinitialiser">
              <i class="bi bi-arrow-counterclockwise"></i>
            </button>
          </div>
        </form>
      </div>

      <div *ngIf="loading" class="alert alert-light border text-center">Chargement...</div>
      <div *ngIf="error" class="alert alert-danger">{{ error }}</div>

      <div *ngIf="!loading && !error && projets.length === 0" class="fr-card p-5 text-center text-secondary">
        <i class="bi bi-inbox fs-1 d-block mb-2"></i>Aucun projet trouvé.
      </div>

      <!-- Grille simplifiée -->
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
                <i class="bi bi-person me-1"></i>{{ p.auteurNom }}<span *ngIf="p.annee"> · {{ p.annee }}</span>
              </span>
              <div class="d-flex gap-1">
                <a *ngIf="p.pdfDisponible && p.pdfUrl" [href]="pdfUrl(p.id)" target="_blank" rel="noopener"
                   class="btn btn-sm btn-light py-1 px-2" title="Ouvrir le PDF">
                  <i class="bi bi-file-earmark-pdf"></i>
                </a>
                <a [routerLink]="['/projets', p.id]" class="btn btn-sm btn-light fw-semibold py-1 px-2">
                  Voir
                </a>
              </div>
            </div>
          </article>
        </div>
      </div>

      <div class="d-flex justify-content-between align-items-center mt-4" *ngIf="totalPages > 1">
        <button class="btn btn-sm btn-outline-secondary" [disabled]="page === 0" (click)="changerPage(page - 1)">
          Précédent
        </button>
        <span class="small text-secondary">Page {{ page + 1 }} / {{ totalPages }}</span>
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
  size = 12;
  totalPages = 0;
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
      if (q) this.filtres.q = q;
      this.charger();
    });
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
    const firstPart = resume.split('|')[0].trim();
    return firstPart || resume;
  }

  cardBackground(p: Projet): string {
    const img = p.imageCouverture || '/assets/projets/default.svg';
    return `linear-gradient(180deg, rgba(8,38,39,0.35) 0%, rgba(8,38,39,0.88) 78%), url('${img}')`;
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

echo "==> 6. Onglet Besoins : recentré uniquement sur les vrais besoins terrain"
cat << 'TS' > frontend/src/app/features/besoins/besoins.component.ts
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
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
          <h1 class="h4 fr-section-title mb-0">Besoins du terrain</h1>
          <p class="small text-secondary mb-0">
            Problèmes réels exprimés par les structures et vérifiés par l’administration
          </p>
        </div>
        <a routerLink="/depot" class="btn btn-primary btn-sm">
          <i class="bi bi-plus-lg me-1"></i>Proposer un besoin
        </a>
      </div>

      <!-- Note renvoyant les projets EPO vers le catalogue -->
      <div class="fr-card p-3 mb-3 d-flex flex-wrap align-items-center justify-content-between gap-2">
        <span class="small text-secondary">
          <i class="bi bi-info-circle text-primary me-1"></i>
          Vous cherchez les <strong>16 sujets tutorés EPO</strong> ? Ils sont désormais classés dans le catalogue.
        </span>
        <a routerLink="/catalogue" class="btn btn-sm btn-outline-primary">Ouvrir le catalogue</a>
      </div>

      <div class="fr-card p-3 mb-4">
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

      <div *ngIf="loading" class="alert alert-light border text-center">Chargement...</div>
      <div *ngIf="error" class="alert alert-danger">{{ error }}</div>

      <div *ngIf="!loading && !error && besoins.length === 0" class="fr-card p-5 text-center text-secondary">
        <i class="bi bi-briefcase fs-1 d-block mb-2"></i>Aucun besoin ouvert pour le moment.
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

          <h2 class="h6 fw-bold mb-1">{{ b.titre }}</h2>
          <div class="small text-secondary mb-3" *ngIf="b.structureNom">
            <i class="bi bi-building me-1"></i><strong>{{ b.structureNom }}</strong>
            <span *ngIf="b.structureType"> — {{ b.structureType }}</span>
          </div>

          <div class="fr-meta-box mb-3">
            <p class="mb-0 text-secondary small" style="white-space: pre-line">{{ b.probleme }}</p>
          </div>

          <div class="small text-secondary mb-3" *ngIf="b.contraintes">
            <strong>Contraintes :</strong> {{ b.contraintes }}
          </div>

          <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 pt-2 border-top">
            <div class="small">
              <ng-container *ngIf="b.structureContact">
                <i class="bi bi-telephone me-1 text-success"></i><strong>Contact :</strong> {{ b.structureContact }}
              </ng-container>
              <span *ngIf="!b.structureContact" class="text-secondary">
                <i class="bi bi-lock me-1"></i>Coordonnées masquées (accord requis)
              </span>
            </div>
            <a routerLink="/depot" class="btn btn-sm btn-outline-primary">Proposer une solution</a>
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
  size = 10;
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

echo "==> 7. Page Informations : ajout du bloc Concepteur"
cat << 'TS' > frontend/src/app/features/informations/informations.component.ts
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
        <p class="mb-0 opacity-75">Relier la formation supérieure burkinabè aux besoins concrets du terrain.</p>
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

      <!-- Concepteur -->
      <div class="fr-card p-4 mb-4">
        <h2 class="h6 fw-bold mb-3"><i class="bi bi-person-badge text-primary me-1"></i>Concepteur de la plateforme</h2>
        <div class="row g-3 small">
          <div class="col-12 col-md-4">
            <div class="fr-meta-box">
              <div class="text-secondary">Nom</div>
              <div class="fw-bold">Yameogo Idrissa</div>
            </div>
          </div>
          <div class="col-6 col-md-4">
            <div class="fr-meta-box">
              <div class="text-secondary">Téléphone</div>
              <div class="fw-bold"><a href="tel:05818959">05818959</a></div>
            </div>
          </div>
          <div class="col-6 col-md-4">
            <div class="fr-meta-box">
              <div class="text-secondary">E-mail</div>
              <div class="fw-bold"><a href="mailto:yamidrissa&#64;epo.gov.bf">yamidrissa&#64;epo.gov.bf</a></div>
            </div>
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
        <p class="small text-secondary mb-1">Pour toute question ou proposition de besoin terrain :</p>
        <div class="fw-semibold">yamidrissa&#64;epo.gov.bf — 05818959 — Ouagadougou, Burkina Faso</div>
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

echo "==> 8. Build Angular de vérification"
(cd frontend && npm run build)

echo ""
echo "=================================================================="
echo "TERMINÉ : Besoins nettoyés (plus d'EPO), navbar redesignée,"
echo "catalogue simplifié avec fond d'image, crédits Yameogo Idrissa ajoutés."
echo "Relance le backend et le frontend puis vérifie http://localhost:4200"
echo "=================================================================="
