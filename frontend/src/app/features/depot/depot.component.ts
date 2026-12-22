import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { ProjetService } from '../../core/services/projet.service';
import { BesoinService } from '../../core/services/besoin.service';
import { DOMAIN_TAXONOMY, DomainTaxonomy } from '../../core/models/taxonomy';

@Component({
  selector: 'app-depot',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink],
  template: `
    <div class="page-wrap">
      <div class="mb-3">
        <h1 class="fr-section-title">Déposer sur FasoRelais</h1>
        <p class="fr-section-sub">Toute publication est vérifiée par l’administration avant mise en ligne.</p>
      </div>

      <div class="row g-3 g-lg-4">
        <div class="col-12 col-lg-8">
          <div class="fr-card p-3 p-md-4">
            <ul class="nav fr-pills gap-2 mb-3">
              <li class="nav-item">
                <button type="button" class="nav-link" [class.active]="onglet === 'projet'" (click)="onglet = 'projet'">
                  <i class="bi bi-journal-code me-1"></i>Projet étudiant (PFE / PFA)
                </button>
              </li>
              <li class="nav-item">
                <button type="button" class="nav-link" [class.active]="onglet === 'besoin'" (click)="onglet = 'besoin'">
                  <i class="bi bi-building-add me-1"></i>Besoin du terrain
                </button>
              </li>
            </ul>

            <!-- ONGLET PROJET -->
            <div *ngIf="onglet === 'projet'">
              <div *ngIf="projetSuccess" class="fr-card p-4 text-center border-success">
                <i class="bi bi-check-circle-fill text-success fs-1 mb-2"></i>
                <h2 class="h5 fw-bold font-heading">Projet déposé avec succès</h2>
                <p class="small text-secondary mb-3">
                  Statut : <span class="fr-badge fr-badge-warning">{{ projetSuccess.statut }}</span>
                  — en attente de validation.
                </p>
                <div class="d-flex justify-content-center gap-2">
                  <a routerLink="/catalogue" class="btn btn-outline-primary btn-sm">Catalogue</a>
                  <button class="btn btn-primary btn-sm" (click)="projetSuccess = null">Nouveau dépôt</button>
                </div>
              </div>

              <div *ngIf="projetError" class="alert alert-danger py-2 small">
                <i class="bi bi-exclamation-triangle me-1"></i>{{ projetError }}
              </div>

              <form *ngIf="!projetSuccess" (ngSubmit)="submitProjet()">
                <!-- 1. Domaine & spécialité -->
                <div class="d-flex align-items-center gap-2 mb-2">
                  <span class="fr-section-badge">1</span>
                  <h2 class="h6 fw-bold mb-0">Classement par domaine et spécialité</h2>
                </div>
                <div class="row g-2 mb-3">
                  <div class="col-12 col-md-6">
                    <label class="form-label">Domaine principal <span class="text-danger">*</span></label>
                    <select class="form-select" name="domaine" [(ngModel)]="projet.domaine" (ngModelChange)="onDomaineChange()" required>
                      <option value="">— Choisir un domaine —</option>
                      <option *ngFor="let d of domaines" [value]="d.name">{{ d.name }}</option>
                    </select>
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Spécialité <span class="text-danger">*</span></label>
                    <select class="form-select" name="specialite" [(ngModel)]="projet.specialite" [disabled]="specialitesDisponibles.length === 0" required>
                      <option value="">— Choisir une spécialité —</option>
                      <option *ngFor="let s of specialitesDisponibles" [value]="s">{{ s }}</option>
                    </select>
                  </div>
                </div>

                <!-- 2. Type & complexité saisie par l'utilisateur -->
                <div class="d-flex align-items-center gap-2 mb-2">
                  <span class="fr-section-badge">2</span>
                  <h2 class="h6 fw-bold mb-0">Complexité et ressources (saisie libre)</h2>
                </div>
                <div class="row g-2 mb-3">
                  <div class="col-12 col-md-4">
                    <label class="form-label">Type <span class="text-danger">*</span></label>
                    <select class="form-select" name="type" [(ngModel)]="projet.type" required>
                      <option value="PFE">PFE — Fin d’études</option>
                      <option value="PFA">PFA — Fin d’année</option>
                      <option value="RECHERCHE">Recherche</option>
                    </select>
                  </div>
                  <div class="col-6 col-md-4">
                    <label class="form-label">Année</label>
                    <input type="number" class="form-control" name="annee" [(ngModel)]="projet.annee" min="2000" max="2100" />
                  </div>
                  <div class="col-6 col-md-4">
                    <label class="form-label">Ville</label>
                    <input class="form-control" name="ville" [(ngModel)]="projet.ville" placeholder="Ouagadougou..." />
                  </div>

                  <div class="col-12 col-md-4">
                    <label class="form-label">Niveau de complexité <span class="text-danger">*</span></label>
                    <select class="form-select" name="niveauComplexite" [(ngModel)]="projet.niveauComplexite" required>
                      <option value="STANDARD">Standard</option>
                      <option value="INTERMEDIAIRE">Intermédiaire</option>
                      <option value="AVANCE">Avancé</option>
                    </select>
                  </div>

                  <div class="col-12 col-md-8">
                    <label class="form-label">Ressources matérielles / RAM requises <span class="text-danger">*</span></label>
                    <input
                      class="form-control"
                      name="ressourcesRequises"
                      [(ngModel)]="projet.ressourcesRequises"
                      placeholder="Saisissez les besoins matériels (ex: 8 Go RAM, 16 Go RAM, 3 VMs, GPU...)"
                      maxlength="200"
                      required
                    />
                  </div>

                  <div class="col-12">
                    <label class="form-label">Description / justification de la complexité <span class="text-danger">*</span></label>
                    <textarea
                      class="form-control"
                      rows="2"
                      name="descriptionComplexite"
                      [(ngModel)]="projet.descriptionComplexite"
                      placeholder="Décrivez la complexité technique (ex: multi-services, scripts d'automatisation, multi-VM, Cloud/Kubernetes, exercice Red/Blue Team...)"
                      required
                    ></textarea>
                  </div>
                </div>

                <!-- 3. Présentation du projet -->
                <div class="d-flex align-items-center gap-2 mb-2">
                  <span class="fr-section-badge">3</span>
                  <h2 class="h6 fw-bold mb-0">Présentation et auteur</h2>
                </div>
                <div class="row g-2 mb-3">
                  <div class="col-12">
                    <label class="form-label">Titre du projet <span class="text-danger">*</span></label>
                    <input class="form-control" name="titre" [(ngModel)]="projet.titre" required maxlength="200" />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Encadrant / Structure</label>
                    <input class="form-control" name="encadrant" [(ngModel)]="projet.encadrant" placeholder="Ex: YaneCode Digital, Enseignant..." />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Auteur <span class="text-danger">*</span></label>
                    <input class="form-control" name="auteurNom" [(ngModel)]="projet.auteurNom" required />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">E-mail de contact</label>
                    <input type="email" class="form-control" name="auteurEmail" [(ngModel)]="projet.auteurEmail" />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Téléphone de contact</label>
                    <input class="form-control" name="auteurTelephone" [(ngModel)]="projet.auteurTelephone" />
                  </div>
                  <div class="col-12">
                    <label class="form-label">Résumé</label>
                    <textarea class="form-control" rows="3" name="resume" [(ngModel)]="projet.resume"></textarea>
                  </div>
                </div>

                <!-- 4. PDF & consentement -->
                <div class="d-flex align-items-center gap-2 mb-2">
                  <span class="fr-section-badge">4</span>
                  <h2 class="h6 fw-bold mb-0">Document PDF et diffusion</h2>
                </div>
                <div class="fr-upload-box mb-2">
                  <i class="bi bi-file-earmark-pdf fs-3 text-primary d-block mb-1"></i>
                  <div class="fw-semibold small mb-1">Fichier PDF obligatoire (max 10 Mo)</div>
                  <input type="file" class="form-control form-control-sm mx-auto" style="max-width:340px;" accept="application/pdf,.pdf" (change)="onPdfSelected($event)" />
                  <div class="small text-success mt-1" *ngIf="pdfFile">{{ pdfFile.name }}</div>
                </div>
                <div class="fr-meta-box mb-3">
                  <div class="form-check">
                    <input class="form-check-input" type="checkbox" id="consentProjet" name="consentementContact" [(ngModel)]="projet.consentementContact" required />
                    <label class="form-check-label small" for="consentProjet">
                      J’autorise la diffusion du projet et l’affichage de mes coordonnées. <span class="text-danger">*</span>
                    </label>
                  </div>
                </div>

                <button class="btn btn-primary w-100 py-2 fw-semibold" type="submit" [disabled]="projetLoading">
                  {{ projetLoading ? 'Envoi...' : 'Soumettre le projet' }}
                </button>
              </form>
            </div>

            <!-- ONGLET BESOIN -->
            <div *ngIf="onglet === 'besoin'">
              <div *ngIf="besoinSuccess" class="fr-card p-4 text-center border-success">
                <i class="bi bi-check-circle-fill text-success fs-1 mb-2"></i>
                <h2 class="h5 fw-bold font-heading">Besoin enregistré</h2>
                <p class="small text-secondary mb-2">Statut : <strong>{{ besoinSuccess.statut }}</strong></p>
                <div class="fr-meta-box d-inline-block px-3 mb-3">
                  Code de suivi : <code class="fw-bold">{{ besoinSuccess.codeSuivi }}</code>
                </div>
                <div class="d-flex justify-content-center gap-2">
                  <button class="btn btn-primary btn-sm" (click)="resetBesoin()">Nouveau besoin</button>
                  <a routerLink="/besoins" class="btn btn-outline-primary btn-sm">Voir les besoins</a>
                </div>
              </div>

              <div *ngIf="besoinError" class="alert alert-danger py-2 small">{{ besoinError }}</div>

              <form *ngIf="!besoinSuccess" (ngSubmit)="submitBesoin()">
                <div class="row g-2 mb-3">
                  <div class="col-12">
                    <label class="form-label">Titre du besoin <span class="text-danger">*</span></label>
                    <input class="form-control" name="btitre" [(ngModel)]="besoin.titre" required />
                  </div>
                  <div class="col-12">
                    <label class="form-label">Problème constaté <span class="text-danger">*</span></label>
                    <textarea class="form-control" rows="3" name="bprobleme" [(ngModel)]="besoin.probleme" required></textarea>
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Lieu</label>
                    <input class="form-control" name="blieu" [(ngModel)]="besoin.lieu" />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Contraintes</label>
                    <input class="form-control" name="bcontraintes" [(ngModel)]="besoin.contraintes" />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Structure <span class="text-danger">*</span></label>
                    <input class="form-control" name="structureNom" [(ngModel)]="besoin.structureNom" required />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Type de structure <span class="text-danger">*</span></label>
                    <input class="form-control" name="structureType" [(ngModel)]="besoin.structureType" required />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Ville structure</label>
                    <input class="form-control" name="structureVille" [(ngModel)]="besoin.structureVille" />
                  </div>
                  <div class="col-12 col-md-6">
                    <label class="form-label">Contact structure</label>
                    <input class="form-control" name="structureContact" [(ngModel)]="besoin.structureContact" />
                  </div>
                </div>
                <div class="fr-meta-box mb-3">
                  <div class="form-check">
                    <input class="form-check-input" type="checkbox" id="consentBesoin" [(ngModel)]="besoin.consentementAffichageCoordonnees" />
                    <label class="form-check-label small" for="consentBesoin">Afficher publiquement les coordonnées</label>
                  </div>
                </div>
                <button class="btn btn-primary w-100 py-2 fw-semibold" type="submit" [disabled]="besoinLoading">
                  {{ besoinLoading ? 'Enregistrement...' : 'Enregistrer le besoin' }}
                </button>
              </form>
            </div>
          </div>
        </div>

        <!-- Colonne latérale -->
        <div class="col-12 col-lg-4">
          <aside class="fr-card p-3 mb-3">
            <h2 class="h6 fw-bold font-heading mb-2">Aperçu du classement</h2>
            <div class="fr-meta-box mb-2">
              <div class="small text-secondary">Domaine</div>
              <div class="fw-semibold small">{{ projet.domaine || 'Non sélectionné' }}</div>
            </div>
            <div class="fr-meta-box mb-2">
              <div class="small text-secondary">Spécialité</div>
              <div class="fw-semibold small">{{ projet.specialite || 'Non sélectionnée' }}</div>
            </div>
            <div class="fr-meta-box mb-2">
              <div class="small text-secondary">Niveau de complexité</div>
              <div class="fw-semibold small">{{ projet.niveauComplexite }}</div>
            </div>
            <div class="fr-meta-box">
              <div class="small text-secondary">Ressources saisies</div>
              <div class="fw-semibold small">{{ projet.ressourcesRequises || 'À saisir' }}</div>
            </div>
          </aside>

          <aside class="fr-card p-3">
            <h2 class="h6 fw-bold font-heading mb-2">Règles de confiance</h2>
            <ul class="small text-secondary ps-3 mb-0 d-grid gap-1">
              <li>Validation humaine obligatoire avant publication.</li>
              <li>PDF uniquement, 10 Mo max.</li>
              <li>Auteur cité et coordonnées avec consentement.</li>
            </ul>
          </aside>
        </div>
      </div>
    </div>
  `
})
export class DepotComponent {
  onglet: 'projet' | 'besoin' = 'projet';
  domaines: DomainTaxonomy[] = DOMAIN_TAXONOMY;
  specialitesDisponibles: string[] = [];

  projet = {
    titre: '',
    type: 'PFE',
    resume: '',
    annee: new Date().getFullYear(),
    domaine: '',
    specialite: '',
    niveauComplexite: 'INTERMEDIAIRE',
    ressourcesRequises: '',
    descriptionComplexite: '',
    ville: '',
    auteurNom: '',
    auteurEmail: '',
    auteurTelephone: '',
    encadrant: '',
    consentementContact: false
  };
  pdfFile: File | null = null;
  projetLoading = false;
  projetError = '';
  projetSuccess: any = null;

  besoin = {
    titre: '', probleme: '', lieu: '', contraintes: '',
    structureNom: '', structureType: '', structureVille: '',
    structureContact: '', consentementAffichageCoordonnees: false
  };
  besoinLoading = false;
  besoinError = '';
  besoinSuccess: any = null;

  constructor(private projetService: ProjetService, private besoinService: BesoinService) {}

  onDomaineChange(): void {
    const found = this.domaines.find(d => d.name === this.projet.domaine);
    this.specialitesDisponibles = found ? [...found.specialties] : [];
    this.projet.specialite = '';
  }

  onPdfSelected(event: Event): void {
    const input = event.target as HTMLInputElement;
    this.pdfFile = input.files && input.files.length ? input.files[0] : null;
  }

  submitProjet(): void {
    this.projetError = '';
    if (!this.projet.domaine) { this.projetError = 'Choisissez un domaine.'; return; }
    if (!this.projet.specialite) { this.projetError = 'Choisissez une spécialité.'; return; }
    if (!this.projet.ressourcesRequises.trim()) { this.projetError = 'Veuillez saisir les ressources matérielles / RAM requises.'; return; }
    if (!this.projet.descriptionComplexite.trim()) { this.projetError = 'Veuillez saisir la description de la complexité.'; return; }
    if (!this.projet.consentementContact) { this.projetError = 'Consentement obligatoire.'; return; }
    if (!this.pdfFile) { this.projetError = 'Le PDF est obligatoire.'; return; }
    if (this.pdfFile.size > 10 * 1024 * 1024) { this.projetError = 'PDF > 10 Mo.'; return; }

    const fd = new FormData();
    fd.append('titre', this.projet.titre.trim());
    fd.append('type', this.projet.type);
    fd.append('domaine', this.projet.domaine);
    fd.append('specialite', this.projet.specialite);
    fd.append('niveauComplexite', this.projet.niveauComplexite);
    fd.append('ressourcesRequises', this.projet.ressourcesRequises.trim());
    fd.append('descriptionComplexite', this.projet.descriptionComplexite.trim());
    if (this.projet.resume) fd.append('resume', this.projet.resume);
    if (this.projet.annee) fd.append('annee', String(this.projet.annee));
    if (this.projet.ville) fd.append('ville', this.projet.ville);
    fd.append('auteurNom', this.projet.auteurNom.trim());
    if (this.projet.auteurEmail) fd.append('auteurEmail', this.projet.auteurEmail);
    if (this.projet.auteurTelephone) fd.append('auteurTelephone', this.projet.auteurTelephone);
    if (this.projet.encadrant) fd.append('encadrant', this.projet.encadrant);
    fd.append('consentementContact', String(this.projet.consentementContact));
    fd.append('pdf', this.pdfFile, this.pdfFile.name);

    this.projetLoading = true;
    this.projetService.deposer(fd).subscribe({
      next: (res) => { this.projetSuccess = res; this.projetLoading = false; },
      error: (err) => { this.projetError = err.message || 'Erreur dépôt'; this.projetLoading = false; }
    });
  }

  submitBesoin(): void {
    this.besoinError = '';
    this.besoinLoading = true;
    this.besoinService.deposer(this.besoin).subscribe({
      next: (res) => { this.besoinSuccess = res; this.besoinLoading = false; },
      error: (err) => { this.besoinError = err.message || 'Erreur besoin'; this.besoinLoading = false; }
    });
  }

  resetBesoin(): void {
    this.besoinSuccess = null;
    this.besoin = {
      titre: '', probleme: '', lieu: '', contraintes: '',
      structureNom: '', structureType: '', structureVille: '',
      structureContact: '', consentementAffichageCoordonnees: false
    };
  }
}
