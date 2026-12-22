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
