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
      <section class="sovereignty-banner mb-4">
        <div class="row align-items-center g-3">
          <div class="col-12 col-lg-8">
            <span class="fr-badge mb-2" style="background:rgba(255,209,0,0.18);color:#FFD100;">
              <i class="bi bi-info-circle"></i> À propos & Gouvernance
            </span>
            <h1>FasoRelais : relier la formation et <span class="hl">la souveraineté numérique</span></h1>
            <p class="mb-0 opacity-75 small">
              Une plateforme conçue à Ouagadougou pour rapprocher les étudiants des besoins réels
              du Burkina Faso et valoriser des solutions locales, utiles et durables.
            </p>
          </div>
          <div class="col-12 col-lg-4 text-lg-end">
            <a routerLink="/catalogue" class="btn btn-yellow rounded-pill px-3 fw-bold me-2">Catalogue</a>
            <a routerLink="/besoins" class="btn btn-outline-light rounded-pill px-3">Besoins terrain</a>
          </div>
        </div>
      </section>

      <div class="row g-3 g-lg-4 mb-4">
        <div class="col-12 col-md-4">
          <div class="home-section h-100 mb-0">
            <div class="section-bar-title mb-2"><i class="bi bi-bullseye text-warning"></i>Notre mission</div>
            <p class="small text-secondary mb-0">
              Permettre aux étudiants burkinabè de travailler sur des problèmes concrets
              (coopératives, communes, centres de santé, PME) tout en garantissant la traçabilité
              académique et le respect des auteurs.
            </p>
          </div>
        </div>
        <div class="col-12 col-md-4">
          <div class="home-section h-100 mb-0">
            <div class="section-bar-title mb-2"><i class="bi bi-shield-check text-warning"></i>Confiance & validation</div>
            <p class="small text-secondary mb-0">
              Aucun contenu n’est publié automatiquement. L’administration vérifie chaque besoin
              auprès de la structure et chaque projet avant publication, avec journalisation des décisions.
            </p>
          </div>
        </div>
        <div class="col-12 col-md-4">
          <div class="home-section h-100 mb-0">
            <div class="section-bar-title mb-2"><i class="bi bi-globe-africa text-warning"></i>Souveraineté numérique</div>
            <p class="small text-secondary mb-0">
              Priorité aux solutions hébergées localement, fonctionnant hors-ligne, accessibles sur mobile
              et adaptées aux langues nationales et aux contraintes énergétiques.
            </p>
          </div>
        </div>
      </div>

      <div class="home-section mb-4">
        <div class="section-bar-title mb-3">Comment utiliser FasoRelais ?</div>
        <div class="row g-3">
          <div class="col-12 col-md-4">
            <div class="fr-meta-box h-100">
              <div class="fw-bold mb-1"><i class="bi bi-mortarboard text-warning me-1"></i>Étudiant / Auteur</div>
              <p class="small text-secondary mb-0">
                Créez votre compte, sélectionnez domaine et spécialité, joignez votre PDF et suivez la validation de votre projet.
              </p>
            </div>
          </div>
          <div class="col-12 col-md-4">
            <div class="fr-meta-box h-100">
              <div class="fw-bold mb-1"><i class="bi bi-building text-warning me-1"></i>Structure / Terrain</div>
              <p class="small text-secondary mb-0">
                Décrivez un besoin réel, choisissez son axe de souveraineté, et recevez un code de suivi unique dès l’enregistrement.
              </p>
            </div>
          </div>
          <div class="col-12 col-md-4">
            <div class="fr-meta-box h-100">
              <div class="fw-bold mb-1"><i class="bi bi-person-badge text-warning me-1"></i>Encadrant / Admin</div>
              <p class="small text-secondary mb-0">
                Vérifiez les dépôts, validez ou refusez avec motif, et consultez l’historique complet dans le journal de validation.
              </p>
            </div>
          </div>
        </div>
      </div>

      <div class="home-section mb-4">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
          <div>
            <div class="section-bar-title">Questions fréquentes (FAQ)</div>
            <div class="section-bar-sub">Tout ce qu’il faut savoir sur les dépôts, la sécurité et la souveraineté numérique.</div>
          </div>
          <span class="fr-badge fr-badge-warning">{{ faq.length }} questions</span>
        </div>

        <div *ngIf="faqError" class="alert alert-warning py-2 small">{{ faqError }}</div>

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
            <p class="small text-secondary mb-2">
              FasoRelais est conçu et développé par <strong>Yameogo Idrissa</strong> dans une démarche
              d’ingénierie locale, sobre et adaptée aux réalités du Burkina Faso.
            </p>
            <div class="d-flex flex-wrap gap-3 small">
              <span><i class="bi bi-telephone me-1 text-warning"></i><a href="tel:05818959" class="text-dark fw-semibold text-decoration-none">05818959</a></span>
              <span><i class="bi bi-envelope me-1 text-warning"></i><a href="mailto:yamidrissa&#64;epo.gov.bf" class="text-dark fw-semibold text-decoration-none">yamidrissa&#64;epo.gov.bf</a></span>
              <span><i class="bi bi-geo-alt me-1 text-warning"></i>Ouagadougou, Burkina Faso</span>
            </div>
          </div>
          <div class="col-12 col-md-4 text-md-end">
            <a routerLink="/confidentialite" class="btn btn-outline-dark btn-sm rounded-pill px-3">
              Politique de confidentialité <i class="bi bi-arrow-right ms-1"></i>
            </a>
          </div>
        </div>
      </div>
    </div>
  `
})
export class InformationsComponent implements OnInit {
  faq: FaqItem[] = [];
  faqError = '';

  fallbackFaq: FaqItem[] = [
    { q: 'Qu’est-ce que FasoRelais ?', r: 'Une plateforme burkinabè qui relie les projets académiques (PFE, PFA, recherche) aux besoins réels des structures locales.' },
    { q: 'Comment un projet est-il validé ?', r: 'Chaque dépôt passe en attente puis est vérifié par l’administration avant publication.' },
    { q: 'Mes coordonnées sont-elles publiques ?', r: 'Uniquement si vous donnez votre consentement explicite lors du dépôt.' }
  ];

  constructor(private infoService: InformationService) {}

  ngOnInit(): void {
    this.infoService.getFaq().subscribe({
      next: (items) => { this.faq = items?.length ? items : this.fallbackFaq; },
      error: () => { this.faq = this.fallbackFaq; this.faqError = 'FAQ locale affichée.'; }
    });
  }
}
