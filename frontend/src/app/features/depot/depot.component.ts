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
      <div class="clean-header mb-4">
        <div>
          <span class="fr-badge fr-badge-primary mb-1">Dépôt rapide &amp; guidé</span>
          <h1>Déposer un <span class="hl">Projet PFE / PFA</span> ou un Besoin</h1>
          <p>Formulaire simplifié en 3 étapes avec enregistrement sécurisé.</p>
        </div>
        <div class="d-flex gap-2">
          <button type="button" class="btn btn-sm px-3"
                  [class.btn-orange]="onglet === 'projet'"
                  [class.btn-outline-dark]="onglet !== 'projet'"
                  (click)="onglet = 'projet'; step = 1">
            Projet étudiant
          </button>
          <button type="button" class="btn btn-sm px-3"
                  [class.btn-orange]="onglet === 'besoin'"
                  [class.btn-outline-dark]="onglet !== 'besoin'"
                  (click)="onglet = 'besoin'; step = 1">
            Besoin terrain
          </button>
        </div>
      </div>

      <!-- BARRE D'ÉVOLUTION PAR ÉTAPE -->
      <div class="depot-progress-wrap" *ngIf="!projetSuccess && !besoinSuccess">
        <div class="depot-progress-head">
          <span>
            <i class="bi bi-signpost-split me-1" style="color:var(--orange);"></i>
            {{ onglet === 'projet' ? 'Progression du dépôt Projet' : 'Progression du dépôt Besoin' }}
          </span>
          <span>{{ pourcentage }}%</span>
        </div>
        <div class="depot-progress-track">
          <div class="depot-progress-fill" [style.width.%]="pourcentage"></div>
        </div>

        <div class="depot-steps-row">
          <div class="depot-step-pill"
               [class.active]="step === 1"
               [class.done]="step > 1"
               (click)="step = 1">
            <span class="num">1</span>
            <span>{{ onglet === 'projet' ? 'Essentiel' : 'Besoin' }}</span>
          </div>
          <div class="depot-step-pill"
               [class.active]="step === 2"
               [class.done]="step > 2"
               (click)="step = 2">
            <span class="num">2</span>
            <span>{{ onglet === 'projet' ? 'Classement &amp; Type' : 'Structure' }}</span>
          </div>
          <div class="depot-step-pill"
               *ngIf="onglet === 'projet'"
               [class.active]="step === 3"
               [class.done]="projetSuccess"
               (click)="step = 3">
            <span class="num">3</span>
            <span>PDF &amp; Envoi</span>
          </div>
        </div>
      </div>

      <!-- ================= ONGLET PROJET ================= -->
      <div *ngIf="onglet === 'projet'">
        <div *ngIf="projetSuccess" class="depot-step-card text-center py-5">
          <i class="bi bi-check-circle-fill fs-1 mb-2 d-block" style="color:var(--orange);"></i>
          <h2 class="h5 fw-bold">Projet déposé avec succès</h2>
          <p class="small text-secondary mb-3">
            Statut : <span class="fr-badge fr-badge-primary">{{ projetSuccess.statut }}</span>
          </p>
          <div class="d-flex justify-content-center gap-2">
            <a routerLink="/catalogue" class="btn btn-outline-dark btn-sm px-3">Catalogue</a>
            <button class="btn btn-orange btn-sm px-3" (click)="resetProjet()">Nouveau dépôt</button>
          </div>
        </div>

        <ng-container *ngIf="!projetSuccess">
          <div *ngIf="projetError" class="alert alert-danger py-2 small mb-3">{{ projetError }}</div>

          <!-- ÉTAPE 1 : ESSENTIEL -->
          <div class="depot-step-card" *ngIf="step === 1">
            <h2 class="depot-step-title">Étape 1 — Informations essentielles</h2>
            <p class="depot-step-sub">Réduisez au minimum : titre, auteur et résumé court.</p>
            <div class="row g-3">
              <div class="col-12">
                <label class="form-label">Titre du projet *</label>
                <input class="form-control" name="titre" [(ngModel)]="projet.titre" required maxlength="180" placeholder="Ex: Plateforme de suivi des coopératives" />
              </div>
              <div class="col-12 col-md-6">
                <label class="form-label">Nom de l’auteur *</label>
                <input class="form-control" name="auteurNom" [(ngModel)]="projet.auteurNom" required placeholder="Ex: Yameogo Idrissa" />
              </div>
              <div class="col-12 col-md-6">
                <label class="form-label">E-mail (optionnel)</label>
                <input type="email" class="form-control" name="auteurEmail" [(ngModel)]="projet.auteurEmail" placeholder="etudiant@epo.gov.bf" />
              </div>
              <div class="col-12">
                <label class="form-label">Résumé court (300 caractères max) *</label>
                <textarea class="form-control" rows="3" name="resume" [(ngModel)]="projet.resume" maxlength="300" required placeholder="Décrivez le projet en quelques lignes..."></textarea>
                <div class="text-end small text-secondary mt-1">{{ (projet.resume || '').length }} / 300</div>
              </div>
            </div>
            <div class="d-flex justify-content-end mt-4">
              <button type="button" class="btn btn-orange px-4 py-2" (click)="suivant()">
                Suivant <i class="bi bi-arrow-right ms-1"></i>
              </button>
            </div>
          </div>

          <!-- ÉTAPE 2 : CLASSEMENT & TYPE -->
          <div class="depot-step-card" *ngIf="step === 2">
            <h2 class="depot-step-title">Étape 2 — Classement &amp; type</h2>
            <p class="depot-step-sub">Choisissez le type (PFE / PFA / Recherche), le domaine et la complexité.</p>
            <div class="row g-3">
              <div class="col-12 col-md-4">
                <label class="form-label">Type de projet *</label>
                <select class="form-select" name="type" [(ngModel)]="projet.type" required>
                  <option value="PFE">PFE</option>
                  <option value="PFA">PFA</option>
                  <option value="RECHERCHE">Recherche</option>
                </select>
              </div>
              <div class="col-12 col-md-4">
                <label class="form-label">Domaine *</label>
                <select class="form-select" name="domaine" [(ngModel)]="projet.domaine" (ngModelChange)="onDomaineChange()" required>
                  <option value="">— Choisir —</option>
                  <option *ngFor="let d of domaines" [value]="d.name">{{ d.name }}</option>
                </select>
              </div>
              <div class="col-12 col-md-4">
                <label class="form-label">Spécialité *</label>
                <select class="form-select" name="specialite" [(ngModel)]="projet.specialite" required>
                  <option value="">— Choisir —</option>
                  <option *ngFor="let s of specialitesDisponibles" [value]="s">{{ s }}</option>
                </select>
              </div>
              <div class="col-12 col-md-6">
                <label class="form-label">Niveau de complexité *</label>
                <select class="form-select" name="niveauComplexite" [(ngModel)]="projet.niveauComplexite">
                  <option value="STANDARD">PFE · Standard (8 Go RAM)</option>
                  <option value="INTERMEDIAIRE">PFE · Intermédiaire</option>
                  <option value="AVANCE">PFE · Avancé (16 Go RAM)</option>
                </select>
              </div>
              <div class="col-12 col-md-3">
                <label class="form-label">Année</label>
                <input type="number" class="form-control" name="annee" [(ngModel)]="projet.annee" />
              </div>
              <div class="col-12 col-md-3">
                <label class="form-label">Ville</label>
                <input class="form-control" name="ville" [(ngModel)]="projet.ville" placeholder="Ouagadougou" />
              </div>
            </div>
            <div class="d-flex justify-content-between mt-4">
              <button type="button" class="btn btn-outline-dark px-4 py-2" (click)="step = 1">
                <i class="bi bi-arrow-left me-1"></i> Retour
              </button>
              <button type="button" class="btn btn-orange px-4 py-2" (click)="suivant()">
                Suivant <i class="bi bi-arrow-right ms-1"></i>
              </button>
            </div>
          </div>

          <!-- ÉTAPE 3 : PDF & ENVOI -->
          <div class="depot-step-card" *ngIf="step === 3">
            <h2 class="depot-step-title">Étape 3 — Document PDF &amp; envoi</h2>
            <p class="depot-step-sub">Joignez le PDF officiel (10 Mo max) et validez la diffusion.</p>

            <div class="upload-shell mb-3">
              <div class="d-flex flex-wrap align-items-center justify-content-between gap-3">
                <div class="d-flex align-items-center gap-3">
                  <span class="badge bg-danger p-2 fs-6">PDF</span>
                  <div>
                    <div class="fw-bold small">Glissez ou sélectionnez votre document PDF</div>
                    <div class="small text-secondary">Format PDF uniquement · 10 Mo maximum</div>
                  </div>
                </div>
                <label class="upload-browse-btn mb-0">
                  <i class="bi bi-folder2-open"></i> Parcourir
                  <input type="file" accept="application/pdf,.pdf" (change)="onPdfSelected($event)" hidden />
                </label>
              </div>
            </div>

            <div class="file-selected-card mb-3" *ngIf="pdfFile">
              <div class="d-flex justify-content-between align-items-center">
                <div class="small fw-bold text-success">
                  <i class="bi bi-file-earmark-pdf me-1"></i>{{ pdfFile.name }} ({{ formatSize(pdfFile.size) }})
                </div>
                <button type="button" class="btn btn-sm text-danger p-0" (click)="pdfFile = null">Retirer</button>
              </div>
            </div>

            <div class="depot-consent-box">
              <input type="checkbox" id="consentProjet" [(ngModel)]="projet.consentementContact" />
              <label class="small mb-0" for="consentProjet">
                J’autorise la diffusion du projet et l’affichage de mes coordonnées. *
              </label>
            </div>

            <div class="d-flex justify-content-between gap-2 mt-4">
              <button type="button" class="btn btn-outline-dark px-4 py-2" (click)="step = 2">
                <i class="bi bi-arrow-left me-1"></i> Retour
              </button>
              <button class="depot-submit-btn flex-grow-1" type="button" [disabled]="projetLoading" (click)="submitProjet()">
                <i class="bi bi-send-fill"></i>
                {{ projetLoading ? 'Envoi en cours...' : 'Soumettre mon projet' }}
              </button>
            </div>
          </div>
        </ng-container>
      </div>

      <!-- ================= ONGLET BESOIN ================= -->
      <div *ngIf="onglet === 'besoin'">
        <div *ngIf="besoinSuccess" class="depot-step-card text-center py-5">
          <i class="bi bi-check-circle-fill fs-1 mb-2 d-block" style="color:var(--orange);"></i>
          <h2 class="h5 fw-bold">Besoin enregistré</h2>
          <p class="small text-secondary mb-2">Code de suivi : <strong style="color:var(--orange);">{{ besoinSuccess.codeSuivi }}</strong></p>
          <button class="btn btn-orange btn-sm px-4" (click)="resetBesoin()">Nouveau besoin</button>
        </div>

        <ng-container *ngIf="!besoinSuccess">
          <div *ngIf="besoinError" class="alert alert-danger py-2 small mb-3">{{ besoinError }}</div>

          <!-- Étape 1 Besoin -->
          <div class="depot-step-card" *ngIf="step === 1">
            <h2 class="depot-step-title">Étape 1 — Le problème terrain</h2>
            <p class="depot-step-sub">Décrivez brièvement le besoin réel constaté.</p>
            <div class="row g-3">
              <div class="col-12">
                <label class="form-label">Titre du besoin *</label>
                <input class="form-control" name="btitre" [(ngModel)]="besoin.titre" required />
              </div>
              <div class="col-12">
                <label class="form-label">Problème constaté *</label>
                <textarea class="form-control" rows="3" name="bprobleme" [(ngModel)]="besoin.probleme" required></textarea>
              </div>
              <div class="col-12 col-md-6">
                <label class="form-label">Lieu</label>
                <input class="form-control" name="blieu" [(ngModel)]="besoin.lieu" placeholder="Ouagadougou..." />
              </div>
              <div class="col-12 col-md-6">
                <label class="form-label">Axe de souveraineté</label>
                <select class="form-select" name="baxe" [(ngModel)]="besoin.axeSouverainete">
                  <option value="Données & Gouvernance locale">Données &amp; Gouvernance locale</option>
                  <option value="Réseaux ruraux & Connectivité">Réseaux ruraux &amp; Connectivité</option>
                  <option value="Santé numérique & Protection des données">Santé numérique</option>
                  <option value="Inclusion & Langues nationales">Langues nationales</option>
                  <option value="Cloud souverain & Hébergement">Cloud souverain</option>
                  <option value="Cybersécurité & Infrastructures critiques">Cybersécurité</option>
                  <option value="Identité & Paiement local">Paiement local</option>
                </select>
              </div>
            </div>
            <div class="d-flex justify-content-end mt-4">
              <button type="button" class="btn btn-orange px-4 py-2" (click)="step = 2">
                Suivant <i class="bi bi-arrow-right ms-1"></i>
              </button>
            </div>
          </div>

          <!-- Étape 2 Besoin -->
          <div class="depot-step-card" *ngIf="step === 2">
            <h2 class="depot-step-title">Étape 2 — Structure demandeuse</h2>
            <p class="depot-step-sub">Identifiez la structure et validez l’enregistrement.</p>
            <div class="row g-3">
              <div class="col-12 col-md-6">
                <label class="form-label">Nom de la structure *</label>
                <input class="form-control" name="structureNom" [(ngModel)]="besoin.structureNom" required />
              </div>
              <div class="col-12 col-md-6">
                <label class="form-label">Type de structure *</label>
                <input class="form-control" name="structureType" [(ngModel)]="besoin.structureType" placeholder="PME, mairie, coopérative..." required />
              </div>
              <div class="col-12 col-md-6">
                <label class="form-label">Contact (téléphone / e-mail)</label>
                <input class="form-control" name="structureContact" [(ngModel)]="besoin.structureContact" />
              </div>
            </div>
            <div class="depot-consent-box">
              <input type="checkbox" id="consentBesoin" [(ngModel)]="besoin.consentementAffichageCoordonnees" />
              <label class="small mb-0" for="consentBesoin">Autoriser l’affichage public des coordonnées</label>
            </div>
            <div class="d-flex justify-content-between gap-2 mt-4">
              <button type="button" class="btn btn-outline-dark px-4 py-2" (click)="step = 1">
                <i class="bi bi-arrow-left me-1"></i> Retour
              </button>
              <button class="depot-submit-btn flex-grow-1" type="button" [disabled]="besoinLoading" (click)="submitBesoin()">
                <i class="bi bi-send-fill"></i>
                {{ besoinLoading ? 'Enregistrement...' : 'Enregistrer le besoin' }}
              </button>
            </div>
          </div>
        </ng-container>
      </div>
    </div>
  `
})
export class DepotComponent {
  onglet: 'projet' | 'besoin' = 'projet';
  step = 1;
  domaines: DomainTaxonomy[] = DOMAIN_TAXONOMY;
  specialitesDisponibles: string[] = [];

  projet = {
    titre: '', type: 'PFE', resume: '', annee: new Date().getFullYear(),
    domaine: '', specialite: '', niveauComplexite: 'INTERMEDIAIRE',
    ressourcesRequises: '8 Go RAM', descriptionComplexite: 'Projet PFE',
    ville: '', auteurNom: '', auteurEmail: '', auteurTelephone: '',
    encadrant: '', consentementContact: false
  };
  pdfFile: File | null = null;
  projetLoading = false;
  projetError = '';
  projetSuccess: any = null;

  besoin = {
    titre: '', probleme: '', lieu: '', axeSouverainete: 'Données & Gouvernance locale',
    contraintes: '', structureNom: '', structureType: '', structureVille: '',
    structureContact: '', consentementAffichageCoordonnees: false
  };
  besoinLoading = false;
  besoinError = '';
  besoinSuccess: any = null;

  constructor(private projetService: ProjetService, private besoinService: BesoinService) {}

  get pourcentage(): number {
    if (this.onglet === 'besoin') return this.step === 1 ? 50 : 100;
    return this.step === 1 ? 33 : this.step === 2 ? 66 : 100;
  }

  suivant(): void {
    this.projetError = '';
    if (this.step === 1) {
      if (!this.projet.titre.trim() || !this.projet.auteurNom.trim() || !this.projet.resume.trim()) {
        this.projetError = 'Veuillez remplir le titre, le nom de l’auteur et le résumé.';
        return;
      }
      this.step = 2;
    } else if (this.step === 2) {
      if (!this.projet.domaine || !this.projet.specialite) {
        this.projetError = 'Veuillez choisir un domaine et une spécialité.';
        return;
      }
      this.step = 3;
    }
  }

  onDomaineChange(): void {
    const found = this.domaines.find(d => d.name === this.projet.domaine);
    this.specialitesDisponibles = found ? [...found.specialties] : [];
    this.projet.specialite = '';
  }

  onPdfSelected(event: Event): void {
    const input = event.target as HTMLInputElement;
    const file = input.files && input.files.length ? input.files[0] : null;
    if (!file) { this.pdfFile = null; return; }
    if (!file.name.toLowerCase().endsWith('.pdf')) { this.projetError = 'PDF uniquement.'; return; }
    if (file.size > 10 * 1024 * 1024) { this.projetError = 'PDF > 10 Mo.'; return; }
    this.projetError = '';
    this.pdfFile = file;
  }

  formatSize(bytes: number): string {
    return bytes < 1024 * 1024 ? `${(bytes / 1024).toFixed(0)} Ko` : `${(bytes / (1024 * 1024)).toFixed(1)} Mo`;
  }

  submitProjet(): void {
    this.projetError = '';
    if (!this.projet.consentementContact) { this.projetError = 'Consentement obligatoire.'; return; }
    if (!this.pdfFile) { this.projetError = 'Le fichier PDF est obligatoire.'; return; }

    const fd = new FormData();
    fd.append('titre', this.projet.titre.trim());
    fd.append('type', this.projet.type);
    fd.append('domaine', this.projet.domaine);
    fd.append('specialite', this.projet.specialite);
    fd.append('niveauComplexite', this.projet.niveauComplexite);
    fd.append('ressourcesRequises', this.projet.ressourcesRequises);
    fd.append('descriptionComplexite', this.projet.descriptionComplexite);
    fd.append('resume', this.projet.resume.trim());
    if (this.projet.annee) fd.append('annee', String(this.projet.annee));
    if (this.projet.ville) fd.append('ville', this.projet.ville);
    fd.append('auteurNom', this.projet.auteurNom.trim());
    if (this.projet.auteurEmail) fd.append('auteurEmail', this.projet.auteurEmail);
    fd.append('consentementContact', String(this.projet.consentementContact));
    fd.append('pdf', this.pdfFile, this.pdfFile.name);

    this.projetLoading = true;
    this.projetService.deposer(fd).subscribe({
      next: (res) => { this.projetSuccess = res; this.projetLoading = false; },
      error: (err) => { this.projetError = err.message || 'Erreur dépôt'; this.projetLoading = false; }
    });
  }

  resetProjet(): void {
    this.projetSuccess = null;
    this.step = 1;
  }

  submitBesoin(): void {
    this.besoinError = '';
    this.besoinLoading = true;
    this.besoinService.deposer(this.besoin).subscribe({
      next: (res) => { this.besoinSuccess = res; this.besoinLoading = false; },
      error: (err) => { this.besoinError = err.message || 'Erreur enregistrement'; this.besoinLoading = false; }
    });
  }

  resetBesoin(): void {
    this.besoinSuccess = null;
    this.step = 1;
  }
}
