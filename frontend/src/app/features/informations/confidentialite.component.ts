import { Component } from '@angular/core';
import { RouterLink } from '@angular/router';
@Component({
  selector:'app-confidentialite', standalone:true, imports:[RouterLink],
  template:`
  <div class="page-wrap"><div class="home-section">
    <span class="fr-badge fr-badge-warning mb-2">Protection des données · Burkina Faso</span>
    <h1 class="h3 fw-bold font-heading mb-2">Politique de confidentialité</h1>
    <p class="small text-secondary mb-4">FasoRelais applique la minimisation des données et respecte les principes de la CIL (loi burkinabè sur la protection des données personnelles).</p>
    <div class="row g-3">
      <div class="col-12 col-md-6"><div class="fr-meta-box h-100"><div class="fw-bold mb-1">1. Données collectées</div><p class="small text-secondary mb-0">Nom, e-mail, téléphone optionnel, structure, résumé de projet, PDF et journaux techniques de sécurité.</p></div></div>
      <div class="col-12 col-md-6"><div class="fr-meta-box h-100"><div class="fw-bold mb-1">2. Finalité</div><p class="small text-secondary mb-0">Publication des projets validés, recensement des besoins terrain et traçabilité des validations.</p></div></div>
      <div class="col-12 col-md-6"><div class="fr-meta-box h-100"><div class="fw-bold mb-1">3. Consentement</div><p class="small text-secondary mb-0">Les coordonnées ne sont affichées qu’avec accord explicite. Les contenus sensibles nécessitent l’autorisation de la structure.</p></div></div>
      <div class="col-12 col-md-6"><div class="fr-meta-box h-100"><div class="fw-bold mb-1">4. Sécurité</div><p class="small text-secondary mb-0">Mots de passe BCrypt, JWT côté admin, contrôle serveur, PDF validés et stockés hors webroot.</p></div></div>
      <div class="col-12 col-md-6"><div class="fr-meta-box h-100"><div class="fw-bold mb-1">5. Vos droits</div><p class="small text-secondary mb-0">Accès, rectification ou retrait sur demande auprès de l’administration.</p></div></div>
      <div class="col-12 col-md-6"><div class="fr-meta-box h-100"><div class="fw-bold mb-1">6. Contact</div><p class="small text-secondary mb-0">Yameogo Idrissa — 05818959 — yamidrissa&#64;epo.gov.bf. Obligations CIL Burkina Faso.</p></div></div>
    </div>
    <div class="mt-4"><a routerLink="/" class="btn btn-black btn-sm rounded-pill px-3">Retour à l’accueil</a></div>
  </div></div>`
})
export class ConfidentialiteComponent {}
