import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { AccueilService } from '../../core/services/accueil.service';
import { AccueilResponse } from '../../core/models/accueil.model';
import { Besoin } from '../../core/models/besoin.model';

@Component({
  selector: 'app-accueil',
  standalone: true,
  imports: [CommonModule, RouterLink],
  template: `
    <!-- ================= 1. HERO PLEINE LARGEUR (SANS RECHERCHE) ================= -->
    <section class="fr-hero-wrap">
      <div class="fr-hero">
        <img
          src="/assets/projets/accueil1.png"
          alt="Étudiants FasoRelais"
          class="fr-hero-photo"
        />
        <div class="fr-hero-overlay"></div>

        <div class="fr-hero-content">
          <div class="fr-hero-left">
            <div class="hero-pill-top">
              <span class="dot"></span>
              Burkina Faso • Éducation • Innovation
            </div>

            <h1 class="hero-title">
              Un écosystème numérique<br />
              au service de <span class="hl">la connaissance</span>
            </h1>

            <p class="hero-desc">
              Explorez, partagez et développez vos projets, accédez à des ressources
              fiables et connectez-vous avec une communauté engagée au Burkina Faso.
            </p>

            <div class="hero-stats">
              <div class="hero-stat">
                <i class="bi bi-mortarboard"></i>
                <div>
                  <strong>{{ data?.projetsPublies ?? 66 }}</strong>
                  Projets publiés
                </div>
              </div>
              <div class="hero-stat">
                <i class="bi bi-folder2-open"></i>
                <div>
                  <strong>{{ data?.besoinsOuverts ?? 2 }}</strong>
                  Besoins ouverts
                </div>
              </div>
              <div class="hero-stat">
                <i class="bi bi-star"></i>
                <div>
                  <strong>5 domaines</strong>
                  Prioritaires
                </div>
              </div>
              <div class="hero-stat">
                <i class="bi bi-patch-check"></i>
                <div>
                  <strong>100%</strong>
                  Vérifiés
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <div class="page-wrap">
      <!-- ================= 2. ACCÈS RAPIDE & PROJETS POPULAIRES ================= -->
      <section class="row g-3 g-lg-4 mb-4">
        <div class="col-12 col-lg-6">
          <div class="home-section h-100 mb-0">
            <div class="d-flex justify-content-between align-items-start mb-3">
              <div>
                <h2 class="section-bar-title">Accès rapide</h2>
                <p class="section-bar-sub">Accédez en un clic à ce dont vous avez besoin</p>
              </div>
            </div>

            <div class="row g-2">
              <div class="col-6">
                <a class="quick-card" routerLink="/catalogue">
                  <div>
                    <div class="fw-bold small">Projets</div>
                    <div class="text-secondary" style="font-size:0.72rem;">Découvrir des projets</div>
                  </div>
                  <span class="quick-icon" style="background:#0d0f0e;color:#FFD100;">
                    <i class="bi bi-rocket-takeoff"></i>
                  </span>
                </a>
              </div>
              <div class="col-6">
                <a class="quick-card" routerLink="/besoins">
                  <div>
                    <div class="fw-bold small">Besoins</div>
                    <div class="text-secondary" style="font-size:0.72rem;">Trouver des besoins</div>
                  </div>
                  <span class="quick-icon" style="background:#FFD100;color:#0d0f0e;">
                    <i class="bi bi-briefcase"></i>
                  </span>
                </a>
              </div>
              <div class="col-6">
                <a class="quick-card" routerLink="/depot">
                  <div>
                    <div class="fw-bold small">Déposer</div>
                    <div class="text-secondary" style="font-size:0.72rem;">Préparer un projet</div>
                  </div>
                  <span class="quick-icon" style="background:#0d0f0e;color:#FFD100;">
                    <i class="bi bi-cloud-arrow-up"></i>
                  </span>
                </a>
              </div>
              <div class="col-6">
                <a class="quick-card" routerLink="/catalogue">
                  <div>
                    <div class="fw-bold small">Catalogue</div>
                    <div class="text-secondary" style="font-size:0.72rem;">Explorer le catalogue</div>
                  </div>
                  <span class="quick-icon" style="background:#0d0f0e;color:#FFD100;">
                    <i class="bi bi-journal-bookmark"></i>
                  </span>
                </a>
              </div>
            </div>
          </div>
        </div>

        <div class="col-12 col-lg-6">
          <div class="home-section h-100 mb-0">
            <div class="d-flex justify-content-between align-items-start mb-3">
              <div>
                <h2 class="section-bar-title">Projets populaires</h2>
                <p class="section-bar-sub">Découvrez les projets les plus consultés</p>
              </div>
              <a routerLink="/catalogue" class="btn btn-sm btn-outline-dark rounded-pill px-3">
                Voir tout <i class="bi bi-arrow-right ms-1"></i>
              </a>
            </div>

            <div class="d-grid gap-2">
              <a class="popular-card" [routerLink]="data?.derniersProjets?.length ? ['/projets', data!.derniersProjets[0].id] : ['/catalogue']">
                <span class="popular-thumb"><i class="bi bi-layers-fill"></i></span>
                <div class="flex-grow-1">
                  <span class="fr-badge fr-badge-success mb-1">Projet</span>
                  <div class="fw-bold small">{{ data?.derniersProjets?.length ? data!.derniersProjets[0].titre : "Plateforme d'aide académique" }}</div>
                  <div class="text-secondary" style="font-size:0.72rem;"><i class="bi bi-eye me-1"></i>1.2k vues</div>
                </div>
                <span class="quick-icon" style="background:#0d0f0e;color:#fff;"><i class="bi bi-arrow-right"></i></span>
              </a>

              <a class="popular-card" [routerLink]="data && data.derniersProjets.length > 1 ? ['/projets', data.derniersProjets[1].id] : ['/catalogue']">
                <span class="popular-thumb"><i class="bi bi-people-fill"></i></span>
                <div class="flex-grow-1">
                  <span class="fr-badge fr-badge-success mb-1">Projet</span>
                  <div class="fw-bold small">{{ data && data.derniersProjets.length > 1 ? data.derniersProjets[1].titre : 'Système de gestion des étudiants' }}</div>
                  <div class="text-secondary" style="font-size:0.72rem;"><i class="bi bi-eye me-1"></i>980 vues</div>
                </div>
                <span class="quick-icon" style="background:#0d0f0e;color:#fff;"><i class="bi bi-arrow-right"></i></span>
              </a>
            </div>
          </div>
        </div>
      </section>

      <!-- ================= 3. POURQUOI CHOISIR FASORELAIS ================= -->
      <section class="home-section home-section-yellow mb-4">
        <div class="why-strip">
          <div style="max-width: 230px;">
            <div class="fw-bold" style="font-size:0.95rem;">Pourquoi choisir FasoRelais ?</div>
            <div class="text-secondary" style="font-size:0.74rem;">
              Une plateforme moderne, simple et sécurisée, conçue pour vous
            </div>
          </div>

          <div class="why-item"><i class="bi bi-lightning-charge-fill"></i> Accès rapide à l'information</div>
          <div class="why-item"><i class="bi bi-shield-check"></i> Vérification garantie des contenus</div>
          <div class="why-item"><i class="bi bi-people-fill"></i> Communauté active d'étudiants</div>
          <div class="why-item"><i class="bi bi-lightbulb"></i> Innovation au cœur de la vision</div>

          <a routerLink="/depot" class="btn btn-black btn-sm rounded-pill px-3">
            Rejoindre la communauté <i class="bi bi-arrow-right ms-1"></i>
          </a>
        </div>
      </section>

      <!-- ================= 4. APPRENDRE + DOMAINES CLÉS ================= -->
      <section class="row g-3 g-lg-4 mb-4">
        <div class="col-12 col-lg-5">
          <div class="home-section h-100 mb-0 p-2">
            <div class="learn-banner h-100">
              <img
                src="/assets/projets/accueil.png"
                alt="Apprendre Partager Innover"
                class="learn-img"
                onerror="this.style.display='none'"
              />
              <div class="learn-content">
                <div class="learn-title">
                  Apprendre<br />Partager<br /><span class="hl">Innover</span>
                </div>
                <p class="small mb-0 opacity-75">
                  Ensemble, construisons<br />le Burkina Faso de demain
                </p>
              </div>
            </div>
          </div>
        </div>

        <div class="col-12 col-lg-7">
          <div class="home-section h-100 mb-0">
            <div class="mb-3">
              <h2 class="section-bar-title">Ressources et domaines clés</h2>
              <p class="section-bar-sub">Explorez des ressources variées pour booster vos connaissances</p>
            </div>

            <div class="row g-2 g-md-3">
              <div class="col-6 col-md-4">
                <a class="domain-tile" routerLink="/catalogue" [queryParams]="{ domaine: 'Data Science & IA' }">
                  <span class="domain-tile-icon" style="background:#e0f2fe;color:#0284c7;"><i class="bi bi-cpu"></i></span>
                  <div class="fw-bold small">Data Science & IA</div>
                  <div class="text-secondary" style="font-size:0.7rem;">Voir les projets liés</div>
                </a>
              </div>
              <div class="col-6 col-md-4">
                <a class="domain-tile" routerLink="/catalogue" [queryParams]="{ domaine: 'Sécurité Offensive (Red Team)' }">
                  <span class="domain-tile-icon" style="background:#fee2e2;color:#dc2626;"><i class="bi bi-shield-shaded"></i></span>
                  <div class="fw-bold small">Sécurité Offensive<br />(Red Team)</div>
                  <div class="text-secondary" style="font-size:0.7rem;">Voir les projets liés</div>
                </a>
              </div>
              <div class="col-6 col-md-4">
                <a class="domain-tile" routerLink="/catalogue" [queryParams]="{ domaine: 'IoT & Embarqué' }">
                  <span class="domain-tile-icon" style="background:#dcfce7;color:#16a34a;"><i class="bi bi-cpu-fill"></i></span>
                  <div class="fw-bold small">IoT & Systèmes<br />Embarqués</div>
                  <div class="text-secondary" style="font-size:0.7rem;">Voir les projets liés</div>
                </a>
              </div>
              <div class="col-6 col-md-4">
                <a class="domain-tile" routerLink="/catalogue" [queryParams]="{ domaine: 'Développement Web & Mobile' }">
                  <span class="domain-tile-icon" style="background:#ede9fe;color:#7c3aed;"><i class="bi bi-code-slash"></i></span>
                  <div class="fw-bold small">Développement<br />Web & Mobile</div>
                  <div class="text-secondary" style="font-size:0.7rem;">Voir les projets liés</div>
                </a>
              </div>
              <div class="col-6 col-md-4">
                <a class="domain-tile" routerLink="/catalogue" [queryParams]="{ domaine: 'Réseaux & Systèmes' }">
                  <span class="domain-tile-icon" style="background:#e0f2fe;color:#0369a1;"><i class="bi bi-diagram-3"></i></span>
                  <div class="fw-bold small">Réseaux & Systèmes</div>
                  <div class="text-secondary" style="font-size:0.7rem;">Voir les projets liés</div>
                </a>
              </div>
              <div class="col-6 col-md-4 d-flex align-items-center justify-content-center">
                <a routerLink="/catalogue" class="btn btn-black btn-sm rounded-pill px-3">
                  Consulter le catalogue <i class="bi bi-arrow-right ms-1"></i>
                </a>
              </div>
            </div>
          </div>
        </div>
      </section>

      <!-- ================= 5. BESOINS DU TERRAIN & COMMENT ÇA MARCHE ================= -->
      <section class="row g-3 g-lg-4">
        <div class="col-12 col-lg-8">
          <div class="home-section h-100 mb-0">
            <div class="d-flex justify-content-between align-items-start mb-3">
              <div>
                <h2 class="section-bar-title">Besoin de terrain</h2>
                <p class="section-bar-sub">Problèmes réels vérifiés ouverts aux étudiants</p>
              </div>
              <a routerLink="/besoins" class="btn btn-sm btn-outline-dark rounded-pill px-3">
                Tous les besoins <i class="bi bi-arrow-right ms-1"></i>
              </a>
            </div>

            <div class="row g-3">
              <div class="col-12 col-md-6" *ngFor="let b of besoinsAffiches()">
                <div class="fr-card need-card">
                  <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="fr-badge fr-badge-success">Vérifié</span>
                    <span class="small text-secondary"><i class="bi bi-geo-alt me-1"></i>{{ b.lieu || 'Ouagadougou' }}</span>
                  </div>
                  <h3 class="h6 fw-bold font-heading mb-1">{{ b.titre }}</h3>
                  <div class="small text-secondary mb-2">{{ b.structureNom || 'Structure terrain' }}</div>
                  <div class="need-box-desc mb-3">{{ b.probleme }}</div>
                  <div class="mt-auto d-flex justify-content-between align-items-center">
                    <a routerLink="/besoins" class="btn btn-sm btn-outline-primary rounded-pill px-3">Détails</a>
                    <code class="small text-secondary">{{ b.codeSuivi }}</code>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>

        <div class="col-12 col-lg-4">
          <div class="home-section h-100 mb-0">
            <div class="mb-3">
              <h2 class="section-bar-title">Comment ça marche ?</h2>
              <p class="section-bar-sub">Un circuit simple, traçable et validé par l'administration.</p>
            </div>

            <div class="d-grid gap-3">
              <div class="d-flex align-items-start gap-2">
                <span class="step-num">1</span>
                <div class="small"><strong>Collecte :</strong> <span class="text-secondary">Besoins terrain</span></div>
              </div>
              <div class="d-flex align-items-start gap-2">
                <span class="step-num">2</span>
                <div class="small"><strong>Vérification :</strong> <span class="text-secondary">Validation admin</span></div>
              </div>
              <div class="d-flex align-items-start gap-2">
                <span class="step-num">3</span>
                <div class="small"><strong>Projet :</strong> <span class="text-secondary">PDF déposé</span></div>
              </div>
              <div class="d-flex align-items-start gap-2">
                <span class="step-num">4</span>
                <div class="small"><strong>Publication :</strong> <span class="text-secondary">Visible & partageable</span></div>
              </div>
            </div>
          </div>
        </div>
      </section>
    </div>
  `
})
export class AccueilComponent implements OnInit {
  data?: AccueilResponse;
  loading = true;
  error = '';

  fallbackBesoins: Besoin[] = [
    {
      id: 1,
      titre: 'Gestion des rendez-vous au centre de santé',
      probleme: "File d'attente manuelle et rendez-vous perdus.",
      lieu: 'Ouagadougou',
      statut: 'VERIFIE_OUVERT',
      structureNom: 'CSPS Bogodogo',
      codeSuivi: 'BES-2026-3CDGZ9',
      consentementAffichageCoordonnees: true
    },
    {
      id: 2,
      titre: 'Suivi des stocks de céréales',
      probleme: 'Les coopératives gèrent leurs stocks sur cahier et perdent des données.',
      lieu: 'Koudougou',
      statut: 'VERIFIE_OUVERT',
      structureNom: 'Coopérative Wend-Panga',
      codeSuivi: 'BES-2026-K4FRR6',
      consentementAffichageCoordonnees: true
    }
  ];

  constructor(private accueilService: AccueilService) {}

  ngOnInit(): void {
    this.accueilService.charger().subscribe({
      next: (res) => { this.data = res; this.loading = false; },
      error: () => { this.loading = false; }
    });
  }

  besoinsAffiches(): Besoin[] {
    return this.data?.besoinsRecents?.length
      ? this.data.besoinsRecents.slice(0, 2)
      : this.fallbackBesoins;
  }
}
