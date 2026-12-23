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
    <div class="page-wrap depot-page-pad">
      <div class="depot-container">
        <!-- En-tête & choix Projet / Besoin -->
        <div class="depot-header">
          <div>
            <h1 class="fr-section-title mb-0">Déposer sur FasoRelais</h1>
            <p class="fr-section-sub">Toute publication est vérifiée par l’administration avant mise en ligne.</p>
          </div>

          <div class="depot-tabs">
            <button type="button" class="depot-tab-btn" [class.active]="onglet === 'projet'" (click)="onglet = 'projet'">
              <i class="bi bi-journal-code"></i>Projet étudiant
            </button>
            <button type="button" class="depot-tab-btn" [class.active]="onglet === 'besoin'" (click)="onglet = 'besoin'">
              <i class="bi bi-building-add"></i>Besoin du terrain
            </button>
          </div>
        </div>

        <!-- ================= ONGLET PROJET ================= -->
        <div *ngIf="onglet === 'projet'">
          <!-- Écran de succès -->
          <div *ngIf="projetSuccess" class="depot-step-card text-center py-5">
            <i class="bi bi-check-circle-fill text-success fs-1 mb-2 d-block"></i>
            <h2 class="h5 fw-bold font-heading">Projet déposé avec succès</h2>
            <p class="small text-secondary mb-3">
              Statut : <span class="fr-badge fr-badge-warning">{{ projetSuccess.statut }}</span> — en attente de validation.
            </p>
            <div class="d-flex justify-content-center gap-2">
              <a routerLink="/catalogue" class="btn btn-outline-dark btn-sm rounded-pill px-3">Voir le catalogue</a>
              <button class="btn btn-yellow btn-sm rounded-pill px-3" (click)="projetSuccess = null">Nouveau dépôt</button>
            </div>
          </div>

          <ng-container *ngIf="!projetSuccess">
            <div *ngIf="projetError" class="alert alert-danger py-2 small mb-3">
              <i class="bi bi-exclamation-triangle me-1"></i>{{ projetError }}
            </div>

            <!-- ÉTAPE 1 : Classement & infos générales -->
            <div class="depot-step-card">
              <div class="depot-step-header">
                <span class="depot-step-num">1</span>
                <div>
                  <h2 class="depot-step-title">Classement et informations du projet</h2>
                  <p class="depot-step-sub">Choisissez le domaine, la spécialité et renseignez le cadre du projet.</p>
                </div>
              </div>

              <div class="row g-3">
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

                <div class="col-12">
                  <label class="form-label">Titre du projet <span class="text-danger">*</span></label>
                  <input class="form-control" name="titre" [(ngModel)]="projet.titre" required maxlength="200" placeholder="Ex: Plateforme de suivi des coopératives agricoles" />
                </div>

                <div class="col-6 col-md-3">
                  <label class="form-label">Type <span class="text-danger">*</span></label>
                  <select class="form-select" name="type" [(ngModel)]="projet.type" required>
                    <option value="PFE">PFE</option>
                    <option value="PFA">PFA</option>
                    <option value="RECHERCHE">Recherche</option>
                  </select>
                </div>
                <div class="col-6 col-md-3">
                  <label class="form-label">Année</label>
                  <input type="number" class="form-control" name="annee" [(ngModel)]="projet.annee" min="2000" max="2100" />
                </div>
                <div class="col-6 col-md-3">
                  <label class="form-label">Ville</label>
                  <input class="form-control" name="ville" [(ngModel)]="projet.ville" placeholder="Ouagadougou..." />
                </div>
                <div class="col-6 col-md-3">
                  <label class="form-label">Encadrant</label>
                  <input class="form-control" name="encadrant" [(ngModel)]="projet.encadrant" placeholder="Enseignant / Structure" />
                </div>
              </div>
            </div>

            <!-- ÉTAPE 2 : Complexité & ressources (saisie libre) -->
            <div class="depot-step-card">
              <div class="depot-step-header">
                <span class="depot-step-num">2</span>
                <div>
                  <h2 class="depot-step-title">Complexité et ressources requises</h2>
                  <p class="depot-step-sub">Précisez le niveau technique et les besoins matériels (RAM, VM, etc.).</p>
                </div>
              </div>

              <div class="row g-3">
                <div class="col-12 col-md-4">
                  <label class="form-label">Niveau de complexité <span class="text-danger">*</span></label>
                  <select class="form-select" name="niveauComplexite" [(ngModel)]="projet.niveauComplexite" required>
                    <option value="STANDARD">Standard</option>
                    <option value="INTERMEDIAIRE">Intermédiaire</option>
                    <option value="AVANCE">Avancé</option>
                  </select>
                </div>
                <div class="col-12 col-md-8">
                  <label class="form-label">Ressources matérielles / RAM <span class="text-danger">*</span></label>
                  <input
                    class="form-control"
                    name="ressourcesRequises"
                    [(ngModel)]="projet.ressourcesRequises"
                    placeholder="Ex: 8 Go RAM, 16 Go RAM, multi-VM, GPU..."
                    maxlength="200"
                    required
                  />
                </div>
                <div class="col-12">
                  <label class="form-label">Description de la complexité <span class="text-danger">*</span></label>
                  <input
                    class="form-control"
                    name="descriptionComplexite"
                    [(ngModel)]="projet.descriptionComplexite"
                    placeholder="Ex: multi-services, scripts d'automatisation, Cloud/Kubernetes..."
                    required
                  />
                </div>
              </div>
            </div>

            <!-- ÉTAPE 3 : Résumé & Auteur -->
            <div class="depot-step-card">
              <div class="depot-step-header">
                <span class="depot-step-num">3</span>
                <div>
                  <h2 class="depot-step-title">Présentation et auteur</h2>
                  <p class="depot-step-sub">Rédigez un résumé clair et renseignez vos coordonnées.</p>
                </div>
              </div>

              <!-- Bloc Résumé style maquette (0 / 500) -->
              <div class="resume-box mb-3">
                <div class="resume-head">
                  <span class="resume-icon"><i class="bi bi-file-text"></i></span>
                  <div>
                    <div class="fw-bold small">Résumé <span class="text-danger">*</span></div>
                    <div class="text-secondary" style="font-size:0.75rem;">Faites un bref résumé de votre projet (max 500 caractères)</div>
                  </div>
                </div>
                <textarea
                  class="resume-textarea"
                  name="resume"
                  [(ngModel)]="projet.resume"
                  maxlength="500"
                  placeholder="Décrivez en quelques mots votre projet..."
                  required
                ></textarea>
                <div class="resume-counter">{{ (projet.resume || '').length }} / 500</div>
              </div>

              <div class="row g-3">
                <div class="col-12 col-md-4">
                  <label class="form-label">Nom de l’auteur <span class="text-danger">*</span></label>
                  <input class="form-control" name="auteurNom" [(ngModel)]="projet.auteurNom" required />
                </div>
                <div class="col-12 col-md-4">
                  <label class="form-label">E-mail</label>
                  <input type="email" class="form-control" name="auteurEmail" [(ngModel)]="projet.auteurEmail" placeholder="etudiant@exemple.bf" />
                </div>
                <div class="col-12 col-md-4">
                  <label class="form-label">Téléphone</label>
                  <input class="form-control" name="auteurTelephone" [(ngModel)]="projet.auteurTelephone" placeholder="+226 ..." />
                </div>
              </div>
            </div>

            <!-- ÉTAPE 4 : Finalisez votre projet (maquette exacte) -->
            <div class="depot-step-card">
              <div class="depot-step-header">
                <span class="depot-step-num">4</span>
                <div>
                  <h2 class="depot-step-title">Finalisez votre projet</h2>
                  <p class="depot-step-sub">Vérifiez les informations et joignez votre document pour soumettre votre projet.</p>
                </div>
              </div>

              <!-- Bloc Upload PDF -->
              <div class="upload-shell mb-1">
                <div class="upload-shell-head">
                  <span class="upload-badge-num">4</span>
                  <div>
                    <div class="fw-bold small">Document PDF et diffusion</div>
                    <div class="text-secondary" style="font-size:0.75rem;">Joignez le document contenant les détails de votre projet.</div>
                  </div>
                </div>

                <div class="upload-grid">
                  <!-- Colonne 1 : Icône PDF -->
                  <div>
                    <div class="upload-pdf-illustration">
                      <span class="pdf-tag">PDF</span>
                    </div>
                  </div>

                  <!-- Colonne 2 : Zone glisser / parcourir -->
                  <div class="upload-drop-center"
                       (dragover)="onDragOver($event)"
                       (drop)="onDrop($event)">
                    <div class="upload-drop-title">Glissez votre document ici</div>
                    <div class="upload-drop-or">ou</div>
                    <label class="upload-browse-btn mb-0">
                      <i class="bi bi-folder2-open"></i>Parcourir les fichiers
                      <input type="file" accept="application/pdf,.pdf" (change)="onPdfSelected($event)" hidden />
                    </label>
                    <div class="upload-hint"><i class="bi bi-info-circle me-1"></i>PDF uniquement • 10 Mo maximum</div>
                  </div>

                  <!-- Colonne 3 : Fichier sélectionné (verte) -->
                  <div>
                    <div class="file-selected-card" *ngIf="pdfFile; else noFile">
                      <div class="file-selected-head">
                        <span>Fichier sélectionné</span>
                        <i class="bi bi-check-circle-fill"></i>
                      </div>
                      <div class="file-selected-row">
                        <i class="bi bi-file-earmark-pdf-fill file-selected-icon"></i>
                        <div>
                          <div class="file-selected-name">{{ pdfFile.name }}</div>
                          <div class="file-selected-size">{{ formatSize(pdfFile.size) }}</div>
                        </div>
                        <button type="button" class="file-selected-remove" title="Supprimer" (click)="clearPdf()">
                          <i class="bi bi-trash"></i>
                        </button>
                      </div>
                    </div>
                    <ng-template #noFile>
                      <div class="fr-meta-box text-center text-secondary small py-3">
                        Aucun fichier sélectionné
                      </div>
                    </ng-template>
                  </div>
                </div>
              </div>

              <!-- Consentement -->
              <div class="depot-consent-box mt-3">
                <input type="checkbox" id="consentProjet" name="consentementContact" [(ngModel)]="projet.consentementContact" required />
                <label class="small mb-0" for="consentProjet">
                  J’autorise la diffusion du projet et l’affichage de mes coordonnées. <span class="text-danger">*</span>
                </label>
              </div>

              <!-- Bouton soumettre -->
              <button class="depot-submit-btn" type="button" [disabled]="projetLoading" (click)="submitProjet()">
                <i class="bi bi-send-fill"></i>
                <span>{{ projetLoading ? 'Envoi en cours...' : 'Soumettre mon projet' }}</span>
                <i class="bi bi-arrow-right"></i>
              </button>
            </div>
          </ng-container>
        </div>

        <!-- ================= ONGLET BESOIN ================= -->
        <div *ngIf="onglet === 'besoin'">
          <div *ngIf="besoinSuccess" class="depot-step-card text-center py-5">
            <i class="bi bi-check-circle-fill text-success fs-1 mb-2 d-block"></i>
            <h2 class="h5 fw-bold font-heading">Besoin enregistré</h2>
            <p class="small text-secondary mb-2">Statut : <strong>{{ besoinSuccess.statut }}</strong></p>
            <div class="fr-meta-box d-inline-block px-4 mb-3">
              Code de suivi : <code class="fw-bold">{{ besoinSuccess.codeSuivi }}</code>
            </div>
            <div class="d-flex justify-content-center gap-2">
              <button class="btn btn-yellow btn-sm rounded-pill px-3" (click)="resetBesoin()">Nouveau besoin</button>
              <a routerLink="/besoins" class="btn btn-outline-dark btn-sm rounded-pill px-3">Voir les besoins</a>
            </div>
          </div>

          <ng-container *ngIf="!besoinSuccess">
            <div *ngIf="besoinError" class="alert alert-danger py-2 small mb-3">{{ besoinError }}</div>

            <div class="depot-step-card">
              <div class="depot-step-header">
                <span class="depot-step-num">1</span>
                <div>
                  <h2 class="depot-step-title">Description du besoin terrain</h2>
                  <p class="depot-step-sub">Expliquez le problème réel rencontré par la structure.</p>
                </div>
              </div>

              <div class="row g-3">
                <div class="col-12">
                  <label class="form-label">Titre du besoin <span class="text-danger">*</span></label>
                  <input class="form-control" name="btitre" [(ngModel)]="besoin.titre" required maxlength="200" />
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
                  <input class="form-control" name="bcontraintes" [(ngModel)]="besoin.contraintes" placeholder="Électricité, connexion, budget..." />
                </div>
              </div>
            </div>

            <div class="depot-step-card">
              <div class="depot-step-header">
                <span class="depot-step-num">2</span>
                <div>
                  <h2 class="depot-step-title">Structure demandeuse</h2>
                  <p class="depot-step-sub">Informations sur l’organisation et consentement d’affichage.</p>
                </div>
              </div>

              <div class="row g-3">
                <div class="col-12 col-md-6">
                  <label class="form-label">Nom de la structure <span class="text-danger">*</span></label>
                  <input class="form-control" name="structureNom" [(ngModel)]="besoin.structureNom" required />
                </div>
                <div class="col-12 col-md-6">
                  <label class="form-label">Type de structure <span class="text-danger">*</span></label>
                  <input class="form-control" name="structureType" [(ngModel)]="besoin.structureType" placeholder="PME, commune, coopérative..." required />
                </div>
                <div class="col-12 col-md-6">
                  <label class="form-label">Ville</label>
                  <input class="form-control" name="structureVille" [(ngModel)]="besoin.structureVille" />
                </div>
                <div class="col-12 col-md-6">
                  <label class="form-label">Contact</label>
                  <input class="form-control" name="structureContact" [(ngModel)]="besoin.structureContact" />
                </div>
              </div>

              <div class="depot-consent-box mt-3">
                <input type="checkbox" id="consentBesoin" [(ngModel)]="besoin.consentementAffichageCoordonnees" />
                <label class="small mb-0" for="consentBesoin">J’autorise l’affichage public des coordonnées de la structure</label>
              </div>

              <button class="depot-submit-btn" type="button" [disabled]="besoinLoading" (click)="submitBesoin()">
                <i class="bi bi-send-fill"></i>
                <span>{{ besoinLoading ? 'Enregistrement...' : 'Enregistrer le besoin' }}</span>
                <i class="bi bi-arrow-right"></i>
              </button>
            </div>
          </ng-container>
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
    this.setPdf(input.files && input.files.length ? input.files[0] : null);
  }

  onDragOver(event: DragEvent): void {
    event.preventDefault();
    event.stopPropagation();
  }

  onDrop(event: DragEvent): void {
    event.preventDefault();
    event.stopPropagation();
    const file = event.dataTransfer?.files?.[0] || null;
    this.setPdf(file);
  }

  setPdf(file: File | null): void {
    if (!file) {
      this.pdfFile = null;
      return;
    }
    if (!file.name.toLowerCase().endsWith('.pdf')) {
      this.projetError = 'Seuls les fichiers PDF sont acceptés.';
      this.pdfFile = null;
      return;
    }
    if (file.size > 10 * 1024 * 1024) {
      this.projetError = 'Le fichier dépasse la taille maximale (10 Mo).';
      this.pdfFile = null;
      return;
    }
    this.projetError = '';
    this.pdfFile = file;
  }

  clearPdf(): void {
    this.pdfFile = null;
  }

  formatSize(bytes: number): string {
    if (bytes < 1024 * 1024) {
      return `${(bytes / 1024).toFixed(0)} Ko`;
    }
    return `${(bytes / (1024 * 1024)).toFixed(1)} Mo`;
  }

  submitProjet(): void {
    this.projetError = '';
    if (!this.projet.domaine) { this.projetError = 'Veuillez choisir un domaine.'; return; }
    if (!this.projet.specialite) { this.projetError = 'Veuillez choisir une spécialité.'; return; }
    if (!this.projet.titre.trim()) { this.projetError = 'Le titre du projet est obligatoire.'; return; }
    if (!this.projet.resume.trim()) { this.projetError = 'Le résumé du projet est obligatoire.'; return; }
    if (!this.projet.ressourcesRequises.trim()) { this.projetError = 'Veuillez saisir les ressources matérielles requises.'; return; }
    if (!this.projet.descriptionComplexite.trim()) { this.projetError = 'Veuillez décrire la complexité du projet.'; return; }
    if (!this.projet.auteurNom.trim()) { this.projetError = 'Le nom de l’auteur est obligatoire.'; return; }
    if (!this.projet.consentementContact) { this.projetError = 'Veuillez accepter la diffusion et l’affichage des coordonnées.'; return; }
    if (!this.pdfFile) { this.projetError = 'Veuillez joindre le document PDF.'; return; }

    const fd = new FormData();
    fd.append('titre', this.projet.titre.trim());
    fd.append('type', this.projet.type);
    fd.append('domaine', this.projet.domaine);
    fd.append('specialite', this.projet.specialite);
    fd.append('niveauComplexite', this.projet.niveauComplexite);
    fd.append('ressourcesRequises', this.projet.ressourcesRequises.trim());
    fd.append('descriptionComplexite', this.projet.descriptionComplexite.trim());
    fd.append('resume', this.projet.resume.trim());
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
      error: (err) => { this.projetError = err.message || 'Erreur lors du dépôt'; this.projetLoading = false; }
    });
  }

  submitBesoin(): void {
    this.besoinError = '';
    this.besoinLoading = true;
    this.besoinService.deposer(this.besoin).subscribe({
      next: (res) => { this.besoinSuccess = res; this.besoinLoading = false; },
      error: (err) => { this.besoinError = err.message || 'Erreur lors de l’enregistrement'; this.besoinLoading = false; }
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
