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
          <span>FasoRelais</span>
        </a>

        <div class="fr-nav-links fr-nav-links-desktop">
          <a class="fr-nav-link" routerLink="/" routerLinkActive="active" [routerLinkActiveOptions]="{ exact: true }">
            <i class="bi bi-house-door-fill"></i>Accueil
          </a>
          <a class="fr-nav-link" routerLink="/catalogue" routerLinkActive="active">
            <i class="bi bi-grid"></i>Catalogue
          </a>
          <a class="fr-nav-link" routerLink="/besoins" routerLinkActive="active">
            <i class="bi bi-briefcase"></i>Besoins
          </a>
          <a class="fr-nav-link" routerLink="/parcours" routerLinkActive="active">
            <i class="bi bi-diagram-3"></i>Parcours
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
            <a class="btn btn-sm btn-outline-dark" routerLink="/connexion">
              <i class="bi bi-person-fill me-1"></i>Connexion
            </a>
            <a class="btn btn-sm btn-orange d-none d-sm-inline-flex" routerLink="/inscription">
              <i class="bi bi-person-plus-fill me-1"></i>Créer un compte
            </a>
          </ng-container>
          <ng-container *ngIf="auth.isLoggedIn()">
            <a *ngIf="auth.isAdmin()" class="btn btn-sm btn-orange" routerLink="/admin">
              <i class="bi bi-speedometer2 me-1"></i>Admin
            </a>
            <button class="btn btn-sm btn-outline-secondary rounded-circle" (click)="logout()" title="Déconnexion">
              <i class="bi bi-box-arrow-right"></i>
            </button>
          </ng-container>
        </div>
      </div>

      <div class="fr-mobile-bar d-lg-none">
        <a routerLink="/" routerLinkActive="active" [routerLinkActiveOptions]="{ exact: true }">
          <i class="bi bi-house-door-fill"></i><span>Accueil</span>
        </a>
        <a routerLink="/catalogue" routerLinkActive="active">
          <i class="bi bi-grid"></i><span>Catalogue</span>
        </a>
        <a routerLink="/besoins" routerLinkActive="active">
          <i class="bi bi-briefcase"></i><span>Besoins</span>
        </a>
        <a routerLink="/parcours" routerLinkActive="active">
          <i class="bi bi-diagram-3"></i><span>Parcours</span>
        </a>
        <a routerLink="/depot" routerLinkActive="active">
          <i class="bi bi-cloud-arrow-up"></i><span>Déposer</span>
        </a>
      </div>
    </nav>

    <main>
      <router-outlet />
    </main>

    <footer class="fr-footer pt-4 pb-3">
      <div class="container">
        <div class="row g-4 pb-3">
          <div class="col-12 col-lg-5">
            <a class="fr-brand mb-2" routerLink="/">
              <span class="fr-brand-mark"><i class="bi bi-people-fill"></i></span>
              <span class="text-white">FasoRelais</span>
            </a>
            <div class="fw-bold mb-0" style="color: var(--fr-orange); font-size: 0.9rem;">
              Ensemble, construisons le savoir de demain
            </div>
          </div>
          <div class="col-6 col-md-3 col-lg-3">
            <div class="d-grid gap-2">
              <a routerLink="/catalogue">Catalogue PFE / PFA</a>
              <a routerLink="/besoins">Besoins du terrain</a>
              <a routerLink="/parcours">Parcours &amp; Spécialités</a>
              <a routerLink="/depot">Déposer un projet</a>
            </div>
          </div>
          <div class="col-6 col-md-4 col-lg-4 text-md-end">
            <div class="fw-bold text-white">Yameogo Idrissa</div>
            <div class="small text-secondary mb-2">
              <span>05818959</span> · <a href="mailto:yamidrissa&#64;epo.gov.bf">yamidrissa&#64;epo.gov.bf</a>
            </div>
            <a routerLink="/confidentialite" class="small fw-semibold" style="color: var(--fr-orange);">
              Politique de confidentialité
            </a>
          </div>
        </div>
        <hr class="border-secondary opacity-25 my-3">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 small text-secondary">
          <span>&copy; {{ annee }} FasoRelais — Conçu par Yameogo Idrissa</span>
          <span>Données personnelles • CIL Burkina Faso</span>
        </div>
      </div>
    </footer>
  `
})
export class AppComponent {
  annee = new Date().getFullYear();
  constructor(public auth: AuthService, private router: Router) {}
  logout(): void { this.auth.logout(); this.router.navigate(['/']); }
}
