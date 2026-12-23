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
        <!-- Logo -->
        <a class="fr-brand" routerLink="/">
          <span class="fr-brand-mark"><i class="bi bi-people-fill"></i></span>
          <span>FasoRelais</span>
        </a>

        <!-- Liens desktop -->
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
          <a class="fr-nav-link" routerLink="/depot" routerLinkActive="active">
            <i class="bi bi-cloud-arrow-up"></i>Déposer
          </a>
          <a class="fr-nav-link" routerLink="/informations" routerLinkActive="active">
            <i class="bi bi-info-circle"></i>À propos
          </a>
        </div>

        <!-- Actions droite -->
        <div class="fr-nav-actions">
          <a class="btn btn-sm btn-link text-dark text-decoration-none d-none d-md-inline-flex align-items-center" routerLink="/catalogue" title="Rechercher">
            <i class="bi bi-search fs-5"></i>
          </a>
          <ng-container *ngIf="!auth.isLoggedIn()">
            <a class="btn btn-sm btn-black" routerLink="/connexion">
              <i class="bi bi-person-fill me-1"></i>Connexion
            </a>
            <a class="btn btn-sm btn-yellow d-none d-sm-inline-flex" routerLink="/depot">
              <i class="bi bi-person-plus-fill me-1"></i>Créer un compte
            </a>
          </ng-container>
          <ng-container *ngIf="auth.isLoggedIn()">
            <a class="btn btn-sm btn-yellow" routerLink="/admin">
              <i class="bi bi-speedometer2 me-1"></i>Admin
            </a>
            <button class="btn btn-sm btn-outline-dark" (click)="logout()" title="Déconnexion">
              <i class="bi bi-box-arrow-right"></i>
            </button>
          </ng-container>
        </div>
      </div>

      <!-- Barre mobile -->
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
        <a routerLink="/depot" routerLinkActive="active">
          <i class="bi bi-cloud-arrow-up"></i><span>Déposer</span>
        </a>
      </div>
    </nav>

    <main>
      <router-outlet />
    </main>

    <!-- Pied de page fidèle à la maquette -->
    <footer class="fr-footer pt-4 pb-3">
      <div class="container position-relative">
        <div class="row g-4 pb-3">
          <div class="col-12 col-lg-5">
            <a class="fr-brand text-white mb-2" routerLink="/">
              <span class="fr-brand-mark"><i class="bi bi-people-fill"></i></span>
              <span class="text-white">FasoRelais</span>
            </a>
            <div class="fw-bold mb-0" style="color: var(--fr-yellow); font-size: 0.92rem;">
              Ensemble, construisons le savoir de demain
            </div>
          </div>

          <div class="col-6 col-md-3 col-lg-3">
            <div class="d-grid gap-2">
              <a routerLink="/catalogue">Catalogue</a>
              <a routerLink="/besoins">Besoins du terrain</a>
              <a routerLink="/depot">Déposer un projet</a>
            </div>
          </div>

          <div class="col-6 col-md-4 col-lg-4 text-md-end">
            <div class="fw-bold text-white">Yameogo Idrissa</div>
            <div class="small text-secondary">
              <span>05818959</span> · <a href="mailto:yamidrissa&#64;epo.gov.bf">yamidrissa&#64;epo.gov.bf</a>
            </div>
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
  logout(): void {
    this.auth.logout();
    this.router.navigate(['/']);
  }
}
