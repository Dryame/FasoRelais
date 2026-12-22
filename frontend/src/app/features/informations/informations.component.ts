import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { InformationService, FaqItem } from '../../core/services/information.service';

@Component({
  selector: 'app-informations',
  standalone: true,
  imports: [CommonModule],
  template: `
    <div class="page-wrap">
      <div class="fr-hero mb-4 p-4">
        <h1 class="h3 fw-bold mb-1">À propos de FasoRelais</h1>
        <p class="mb-0 opacity-75">Relier la formation supérieure burkinabè aux besoins concrets du terrain.</p>
      </div>

      <div class="row g-4 mb-4">
        <div class="col-12 col-md-6">
          <div class="fr-card p-4 h-100">
            <h2 class="h6 fw-bold mb-2"><i class="bi bi-bullseye text-primary me-1"></i>Notre mission</h2>
            <p class="small text-secondary mb-0">
              FasoRelais permet aux étudiants de travailler sur des sujets utiles aux PME,
              communes, associations, coopératives et centres de santé, tout en assurant
              une traçabilité académique (PFE, PFA, recherche).
            </p>
          </div>
        </div>
        <div class="col-12 col-md-6">
          <div class="fr-card p-4 h-100">
            <h2 class="h6 fw-bold mb-2"><i class="bi bi-shield-lock text-primary me-1"></i>Règles de confiance</h2>
            <ul class="small text-secondary mb-0 ps-3 d-grid gap-1">
              <li>Validation humaine obligatoire avant toute publication.</li>
              <li>Auteur toujours cité.</li>
              <li>Coordonnées affichées uniquement avec consentement explicite.</li>
              <li>Fichiers PDF contrôlés (type, taille max 10 Mo).</li>
            </ul>
          </div>
        </div>
      </div>

      <!-- Concepteur -->
      <div class="fr-card p-4 mb-4">
        <h2 class="h6 fw-bold mb-3"><i class="bi bi-person-badge text-primary me-1"></i>Concepteur de la plateforme</h2>
        <div class="row g-3 small">
          <div class="col-12 col-md-4">
            <div class="fr-meta-box">
              <div class="text-secondary">Nom</div>
              <div class="fw-bold">Yameogo Idrissa</div>
            </div>
          </div>
          <div class="col-6 col-md-4">
            <div class="fr-meta-box">
              <div class="text-secondary">Téléphone</div>
              <div class="fw-bold"><a href="tel:05818959">05818959</a></div>
            </div>
          </div>
          <div class="col-6 col-md-4">
            <div class="fr-meta-box">
              <div class="text-secondary">E-mail</div>
              <div class="fw-bold"><a href="mailto:yamidrissa&#64;epo.gov.bf">yamidrissa&#64;epo.gov.bf</a></div>
            </div>
          </div>
        </div>
      </div>

      <div class="fr-card p-4 mb-4">
        <h2 class="h6 fw-bold mb-3"><i class="bi bi-question-circle text-primary me-1"></i>Questions fréquentes</h2>
        <div *ngIf="faqError" class="alert alert-warning py-2 small">{{ faqError }}</div>
        <div class="accordion" id="faqAccordion" *ngIf="faq.length > 0">
          <div class="accordion-item" *ngFor="let item of faq; let i = index">
            <h2 class="accordion-header">
              <button class="accordion-button collapsed fw-semibold small" type="button"
                      data-bs-toggle="collapse" [attr.data-bs-target]="'#faq-' + i">
                {{ item.q }}
              </button>
            </h2>
            <div [id]="'faq-' + i" class="accordion-collapse collapse" data-bs-parent="#faqAccordion">
              <div class="accordion-body small text-secondary">{{ item.r }}</div>
            </div>
          </div>
        </div>
      </div>

      <div class="fr-card p-4">
        <h2 class="h6 fw-bold mb-2"><i class="bi bi-envelope text-primary me-1"></i>Contact</h2>
        <p class="small text-secondary mb-1">Pour toute question ou proposition de besoin terrain :</p>
        <div class="fw-semibold">yamidrissa&#64;epo.gov.bf — 05818959 — Ouagadougou, Burkina Faso</div>
      </div>
    </div>
  `
})
export class InformationsComponent implements OnInit {
  faq: FaqItem[] = [];
  faqError = '';
  constructor(private infoService: InformationService) {}
  ngOnInit(): void {
    this.infoService.getFaq().subscribe({
      next: (items) => (this.faq = items),
      error: (err) => (this.faqError = err.message || 'FAQ indisponible')
    });
  }
}
