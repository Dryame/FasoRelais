import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { AccueilService } from '../../core/services/accueil.service';
import { AccueilResponse } from '../../core/models/accueil.model';

@Component({
  selector: 'app-accueil',
  standalone: true,
  imports: [CommonModule, RouterLink],
  template: `
    <!-- 1. HERO SANS FORMULAIRE ET SANS DÉGRADATION -->
    <section class="hero-model">
      <img src="/assets/projets/accueil1.png" alt="FasoRelais" class="hero-model-bg" />
      <div class="hero-seal d-none d-lg-flex">
        <i class="bi bi-patch-check-fill fs-4 mb-1" style="color: var(--orange);"></i>
        <span>100%<br />VÉRIFIÉ</span>
      </div>

      <div class="hero-model-inner">
        <h1 class="hero-model-title">
          Trouvez votre <span>projet PFE</span>, PFA ou besoin terrain.
        </h1>
      </div>
    </section>

    <!-- 2. BANDEAU BLEU MARINE : 5 DOMAINES CLÉS -->
    <section class="navy-band">
      <div class="navy-band-sub">Projets par domaine</div>
      <h2 class="navy-band-title">Explorer les domaines clés</h2>

      <div class="domain-boxes-5">
        <a class="domain-box-card" routerLink="/catalogue" [queryParams]="{ domaine: 'Data Science & IA' }">
          <span class="domain-box-icon"><i class="bi bi-cpu"></i></span>
          <h3>Data Science &amp; IA</h3>
          <span>Voir les projets liés</span>
        </a>
        <a class="domain-box-card" routerLink="/catalogue" [queryParams]="{ domaine: 'Sécurité Offensive (Red Team)' }">
          <span class="domain-box-icon"><i class="bi bi-shield-lock"></i></span>
          <h3>Cybersécurité</h3>
          <span>Red Team &amp; Blue Team</span>
        </a>
        <a class="domain-box-card" routerLink="/catalogue" [queryParams]="{ domaine: 'IoT & Embarqué' }">
          <span class="domain-box-icon"><i class="bi bi-router"></i></span>
          <h3>IoT &amp; Embarqué</h3>
          <span>Systèmes connectés</span>
        </a>
        <a class="domain-box-card" routerLink="/catalogue" [queryParams]="{ domaine: 'Développement Web & Mobile' }">
          <span class="domain-box-icon"><i class="bi bi-code-slash"></i></span>
          <h3>Web &amp; Mobile</h3>
          <span>Applications modernes</span>
        </a>
        <a class="domain-box-card" routerLink="/catalogue" [queryParams]="{ domaine: 'Réseaux & Systèmes' }">
          <span class="domain-box-icon"><i class="bi bi-hdd-network"></i></span>
          <h3>Réseaux &amp; Systèmes</h3>
          <span>Infrastructure &amp; Cloud</span>
        </a>
      </div>
    </section>

    <!-- 3. SECTION BLANCHE : PROJETS RÉCENTS -->
    <section class="white-band">
      <div class="white-band-head">
        <div>
          <div class="navy-band-sub text-start" style="color: var(--orange);">Publications récentes</div>
          <h2>Derniers projets PFE &amp; PFA validés</h2>
        </div>
        <div class="d-flex gap-2 flex-wrap">
          <a routerLink="/catalogue" class="btn btn-orange btn-sm">Tous les projets</a>
          <a routerLink="/besoins" class="btn btn-outline-dark btn-sm">Besoins terrain</a>
          <a routerLink="/parcours" class="btn btn-outline-dark btn-sm">Parcours</a>
        </div>
      </div>

      <div class="list-cards-3">
        <article class="list-model-card" *ngFor="let p of projetsAffiches">
          <div class="list-model-img" [style.background-image]="bgProjet(p)">
            <span class="editorial-pfe-badge">{{ p.type || 'PFE' }}</span>
            <span class="fr-badge fr-badge-neutral">{{ p.annee || 2026 }}</span>
          </div>
          <div class="list-model-body">
            <div class="list-model-price">
              <i class="bi bi-patch-check-fill me-1"></i>{{ p.domaine || 'Projet Souverain' }}
            </div>
            <h3 class="list-model-title">{{ p.titre }}</h3>
            <div class="list-model-meta">
              <i class="bi bi-person me-1"></i>{{ p.auteurNom }}
              <span *ngIf="p.ville"> · {{ p.ville }}</span>
            </div>
            <div class="list-model-footer">
              <span class="small text-secondary">
                <i class="bi bi-mortarboard me-1"></i>{{ p.encadrant || 'YaneCode / EPO' }}
              </span>
              <a [routerLink]="['/projets', p.id]" class="btn btn-black btn-sm">Détails</a>
            </div>
          </div>
        </article>
      </div>
    </section>

    <!-- 4. BANDEAU BAS BLEU MARINE : PARCOURS & PARTENAIRES -->
    <section class="dark-showcase">
      <div class="navy-band-sub">Notre écosystème</div>
      <h2 class="dark-showcase-title">Parcours souverains &amp; partenaires stratégiques</h2>

      <div class="showcase-collage">
        <a class="showcase-tile" routerLink="/parcours" style="background-image:url('/assets/projets/sec-offensive.svg');">
          <div class="showcase-tile-content">
            <strong>Cybersécurité</strong>
            <span>Red Team · SOC · DFIR · GRC</span>
          </div>
        </a>
        <a class="showcase-tile" routerLink="/parcours" style="background-image:url('/assets/projets/yc-13.svg');">
          <div class="showcase-tile-content">
            <strong>Développement Web &amp; Mobile</strong>
            <span>Angular · Spring Boot · Flutter</span>
          </div>
        </a>
        <a class="showcase-tile" routerLink="/parcours" style="background-image:url('/assets/projets/epo-02.svg');">
          <div class="showcase-tile-content">
            <strong>Réseaux &amp; Systèmes</strong>
            <span>Linux · Cisco · NetDevOps</span>
          </div>
        </a>
        <a class="showcase-tile" routerLink="/besoins" style="background-image:url('/assets/projets/accueil.png');">
          <div class="showcase-tile-content">
            <strong>Partenaires Terrain</strong>
            <span>ANPTIC · Coopératives · Mairies · CSPS</span>
          </div>
        </a>
      </div>
    </section>
  `
})
export class AccueilComponent implements OnInit {
  data?: AccueilResponse;

  fallbackProjets = [
    { id: 1, titre: 'Audit de conformité et tests de résilience (Red / Purple / Blue Team)', type: 'PFE', annee: 2026, domaine: 'Sécurité Offensive', auteurNom: 'Yameogo Idrissa', ville: 'Ouagadougou', encadrant: 'YaneCode Digital', imageCouverture: '/assets/projets/sec-grc.svg' },
    { id: 2, titre: 'Conteneurisation et orchestration d’une application web multi-tiers', type: 'PFE', annee: 2026, domaine: 'Réseaux & Systèmes', auteurNom: 'Yameogo Idrissa', ville: 'Ouagadougou', encadrant: 'YaneCode Digital', imageCouverture: '/assets/projets/epo-06.svg' },
    { id: 3, titre: 'Application web de gestion et de suivi de flotte logistique en temps réel', type: 'PFE', annee: 2026, domaine: 'Développement Web & Mobile', auteurNom: 'Yameogo Idrissa', ville: 'Ouagadougou', encadrant: 'YaneCode Digital', imageCouverture: '/assets/projets/yc-13.svg' }
  ];

  projetsAffiches: any[] = this.fallbackProjets;

  constructor(private accueilService: AccueilService) {}

  ngOnInit(): void {
    this.accueilService.charger().subscribe({
      next: (res) => {
        this.data = res;
        if (res.derniersProjets && res.derniersProjets.length > 0) {
          this.projetsAffiches = res.derniersProjets.slice(0, 3);
        }
      },
      error: () => {}
    });
  }

  bgProjet(p: any): string {
    const img = p.imageCouverture || '/assets/projets/default.svg';
    return `linear-gradient(180deg, rgba(11,28,54,0.08) 0%, rgba(11,28,54,0.62) 100%), url('${img}')`;
  }
}
