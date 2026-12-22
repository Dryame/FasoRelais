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
