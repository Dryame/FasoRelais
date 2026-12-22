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
    { name: 'Sécurité Offensive (Red Team)', icon: 'bi-crosshair', colorBg: '#fee2e2', colorFg: '#b91c1c', slug: 'Cybersécurité & Blockchain' },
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
