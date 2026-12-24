import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { InformationService, FaqItem } from '../../core/services/information.service';

@Component({
  selector: 'app-informations',
  standalone: true,
  imports: [CommonModule, RouterLink],
  template: `
    <div class="page-wrap">
      
      <div class="clean-header mb-4">
        <div>
          <span class="fr-badge fr-badge-primary mb-1">À propos &amp; Gouvernance</span>
          <h1>FasoRelais : relier la formation et <span class="hl">la souveraineté numérique</span></h1>
          <p>Une plateforme conçue à Ouagadougou pour rapprocher les étudiants des besoins réels du Burkina Faso.</p>
        </div>
        <a routerLink="/confidentialite" class="btn btn-black btn-sm rounded-pill px-3">Politique de confidentialité</a>
      </div>

      <div class="row g-4 mb-4">
        <div class="col-12 col-md-4">
          <div class="home-section h-100 mb-0">
            <div class="section-bar-title mb-2">Notre mission</div>
            <p class="small text-secondary mb-0">
              Permettre aux étudiants de travailler sur des problèmes concrets (coopératives, communes, centres de santé, PME) tout en assurant la traçabilité académique.
            </p>
          </div>
        </div>
        <div class="col-12 col-md-4">
          <div class="home-section h-100 mb-0">
            <div class="section-bar-title mb-2">Validation humaine</div>
            <p class="small text-secondary mb-0">
              Aucun contenu n’est publié automatiquement : l’administration vérifie chaque besoin et chaque projet PFE/PFA avant publication.
            </p>
          </div>
        </div>
        <div class="col-12 col-md-4">
          <div class="home-section h-100 mb-0">
            <div class="section-bar-title mb-2">Souveraineté numérique</div>
            <p class="small text-secondary mb-0">
              Priorité aux solutions hébergées localement, fonctionnant hors-ligne, accessibles sur mobile et adaptées aux langues nationales.
            </p>
          </div>
        </div>
      </div>

      <div class="home-section mb-4">
        <div class="section-bar-title mb-3">Guide par profil</div>
        <div class="row g-3">
          <div class="col-12 col-md-4">
            <div class="fr-meta-box h-100">
              <div class="fw-bold mb-1">Étudiant / Auteur</div>
              <p class="small text-secondary mb-0">Créez votre compte, choisissez domaine et spécialité, joignez votre PDF et suivez la validation.</p>
            </div>
          </div>
          <div class="col-12 col-md-4">
            <div class="fr-meta-box h-100">
              <div class="fw-bold mb-1">Structure / Terrain</div>
              <p class="small text-secondary mb-0">Décrivez un besoin réel, choisissez son axe de souveraineté et recevez un code de suivi unique.</p>
            </div>
          </div>
          <div class="col-12 col-md-4">
            <div class="fr-meta-box h-100">
              <div class="fw-bold mb-1">Encadrant / Administrateur</div>
              <p class="small text-secondary mb-0">Validez ou refusez les dépôts avec motif et consultez le journal complet des validations.</p>
            </div>
          </div>
        </div>
      </div>

      <div class="home-section mb-4">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
          <div>
            <div class="section-bar-title">Questions fréquentes (FAQ)</div>
            <div class="section-bar-sub">Dépôts, sécurité, souveraineté numérique et PFE.</div>
          </div>
          <span class="fr-badge fr-badge-primary">{{ faq.length }} questions</span>
        </div>
        <div class="accordion" id="faqAccordion">
          <div class="accordion-item mb-2 border rounded-3 overflow-hidden" *ngFor="let item of faq; let i = index">
            <h2 class="accordion-header">
              <button class="accordion-button collapsed fw-semibold small" type="button"
                      data-bs-toggle="collapse" [attr.data-bs-target]="'#faq-' + i">
                {{ i + 1 }}. {{ item.q }}
              </button>
            </h2>
            <div [id]="'faq-' + i" class="accordion-collapse collapse" data-bs-parent="#faqAccordion">
              <div class="accordion-body small text-secondary">{{ item.r }}</div>
            </div>
          </div>
        </div>
      </div>

      <div class="home-section">
        <div class="row g-3 align-items-center">
          <div class="col-12 col-md-8">
            <div class="section-bar-title mb-2">Concepteur de la plateforme</div>
            <p class="small text-secondary mb-2">FasoRelais est conçu et développé par <strong>Yameogo Idrissa</strong>.</p>
            <div class="d-flex flex-wrap gap-3 small">
              <span><i class="bi bi-telephone me-1" style="color:var(--fr-orange);"></i>05818959</span>
              <span><i class="bi bi-envelope me-1" style="color:var(--fr-orange);"></i>yamidrissa&#64;epo.gov.bf</span>
              <span><i class="bi bi-geo-alt me-1" style="color:var(--fr-orange);"></i>Ouagadougou, Burkina Faso</span>
            </div>
          </div>
          <div class="col-12 col-md-4 text-md-end">
            <a routerLink="/confidentialite" class="btn btn-black btn-sm rounded-pill px-3">
              Politique de confidentialité <i class="bi bi-arrow-right ms-1"></i>
            </a>
          </div>
        </div>
      </div>
    </div>
  `
})
export class InformationsComponent implements OnInit {
  faq: FaqItem[] = [
    { q: 'Qu’est-ce que FasoRelais ?', r: 'Une plateforme burkinabè qui relie les projets PFE, PFA et recherche aux besoins réels des structures locales.' },
    { q: 'Comment un projet est-il validé ?', r: 'Chaque dépôt passe en attente puis est vérifié par l’administration avant publication.' },
    { q: 'Mes coordonnées sont-elles publiques ?', r: 'Uniquement si vous donnez votre consentement explicite lors du dépôt.' }
  ];
  constructor(private infoService: InformationService) {}
  ngOnInit(): void {
    this.infoService.getFaq().subscribe({
      next: (items) => { if (items?.length) this.faq = items; },
      error: () => {}
    });
  }
}
