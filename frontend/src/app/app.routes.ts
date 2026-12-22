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
    path: 'projets/:id',
    loadComponent: () => import('./features/projet-detail/projet-detail.component').then(m => m.ProjetDetailComponent)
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
