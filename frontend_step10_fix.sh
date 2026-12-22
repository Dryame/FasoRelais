#!/usr/bin/env bash
set -euo pipefail

echo "==> Correction Étape 10 : création des composants provisoires et rebuild"

FE="frontend/src/app"

mkdir -p \
  "$FE/features/catalogue" \
  "$FE/features/besoins" \
  "$FE/features/depot" \
  "$FE/features/admin/dashboard"

# 1. CatalogueComponent provisoire
cat << 'TS' > "$FE/features/catalogue/catalogue.component.ts"
import { Component } from '@angular/core';
import { RouterLink } from '@angular/router';

@Component({
  selector: 'app-catalogue',
  standalone: true,
  imports: [RouterLink],
  template: `
    <div class="mobile-container">
      <div class="card p-4">
        <h1 class="h4 fw-bold">Catalogue des projets</h1>
        <p class="text-muted mb-0">Module en cours de construction (étape suivante).</p>
        <a routerLink="/" class="btn btn-sm btn-outline-primary mt-3">Retour à l’accueil</a>
      </div>
    </div>
  `
})
export class CatalogueComponent {}
TS

# 2. BesoinsComponent provisoire
cat << 'TS' > "$FE/features/besoins/besoins.component.ts"
import { Component } from '@angular/core';
import { RouterLink } from '@angular/router';

@Component({
  selector: 'app-besoins',
  standalone: true,
  imports: [RouterLink],
  template: `
    <div class="mobile-container">
      <div class="card p-4">
        <h1 class="h4 fw-bold">Besoins du terrain</h1>
        <p class="text-muted mb-0">Module en cours de construction (étape suivante).</p>
        <a routerLink="/" class="btn btn-sm btn-outline-primary mt-3">Retour à l’accueil</a>
      </div>
    </div>
  `
})
export class BesoinsComponent {}
TS

# 3. DepotComponent provisoire
cat << 'TS' > "$FE/features/depot/depot.component.ts"
import { Component } from '@angular/core';
import { RouterLink } from '@angular/router';

@Component({
  selector: 'app-depot',
  standalone: true,
  imports: [RouterLink],
  template: `
    <div class="mobile-container">
      <div class="card p-4">
        <h1 class="h4 fw-bold">Déposer un projet ou un besoin</h1>
        <p class="text-muted mb-0">Module en cours de construction (étape suivante).</p>
        <a routerLink="/" class="btn btn-sm btn-outline-primary mt-3">Retour à l’accueil</a>
      </div>
    </div>
  `
})
export class DepotComponent {}
TS

# 4. AdminDashboardComponent provisoire
cat << 'TS' > "$FE/features/admin/dashboard/dashboard.component.ts"
import { Component } from '@angular/core';
import { RouterLink } from '@angular/router';
import { AuthService } from '../../../core/services/auth.service';

@Component({
  selector: 'app-admin-dashboard',
  standalone: true,
  imports: [RouterLink],
  template: `
    <div class="mobile-container">
      <div class="card p-4">
        <h1 class="h4 fw-bold">Tableau de bord administration</h1>
        <p class="text-muted">Connecté en tant que : <strong>{{ auth.getEmail() }}</strong></p>
        <p class="text-muted mb-3">La file d’attente de validation sera disponible à l’étape suivante.</p>
        <a routerLink="/" class="btn btn-sm btn-outline-primary">Retour à l’accueil</a>
      </div>
    </div>
  `
})
export class AdminDashboardComponent {
  constructor(public auth: AuthService) {}
}
TS

# Nettoyage des routes (sans .catch inutile maintenant que les fichiers existent)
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

echo "==> Étape 10 corrigée avec succès."
