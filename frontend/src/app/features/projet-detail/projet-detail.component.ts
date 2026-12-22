import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { ProjetService } from '../../core/services/projet.service';
import { Projet } from '../../core/models/projet.model';
import { FileSizePipe } from '../../shared/pipes/file-size.pipe';
import { WhatsappUtil } from '../../shared/utils/whatsapp.util';

@Component({
  selector: 'app-projet-detail',
  standalone: true,
  imports: [CommonModule, RouterLink, FileSizePipe],
  template: `
    <div class="page-wrap">
      <div class="mb-3">
        <a routerLink="/catalogue" class="small text-decoration-none text-secondary">
          <i class="bi bi-arrow-left me-1"></i>Retour au catalogue
        </a>
      </div>

      <div *ngIf="loading" class="alert alert-light border text-center">Chargement de la fiche...</div>
      <div *ngIf="error" class="alert alert-danger">{{ error }}</div>

      <div class="row g-4" *ngIf="projet">
        <div class="col-12 col-lg-8">
          <article class="fr-card p-4">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
              <span class="fr-badge fr-badge-primary">{{ projet.type }}</span>
              <span class="small text-secondary" *ngIf="projet.annee">Année {{ projet.annee }}</span>
            </div>
            <h1 class="h4 fw-bold mb-3">{{ projet.titre }}</h1>

            <div class="fr-meta-box mb-4" *ngIf="projet.resume">
              <div class="fw-semibold mb-1 small text-uppercase text-secondary">Résumé</div>
              <p class="mb-0 text-secondary" style="white-space: pre-line">{{ projet.resume }}</p>
            </div>

            <div class="d-flex flex-wrap gap-2">
              <a *ngIf="projet.pdfDisponible && projet.pdfUrl" [href]="pdfUrl(projet.id)" target="_blank" rel="noopener" class="btn btn-primary">
                <i class="bi bi-file-earmark-pdf me-1"></i>Ouvrir le PDF
                <span class="small opacity-75 ms-1" *ngIf="projet.taillePdf">({{ projet.taillePdf | fileSize }})</span>
              </a>
              <button type="button" class="btn btn-outline-success" (click)="partager()">
                <i class="bi bi-whatsapp me-1"></i>Partager sur WhatsApp
              </button>
            </div>
          </article>
        </div>

        <div class="col-12 col-lg-4">
          <aside class="fr-card p-4 mb-3">
            <h2 class="h6 fw-bold mb-3">Informations clés</h2>
            <ul class="list-unstyled d-grid gap-2 mb-0 small">
              <li><i class="bi bi-person me-2 text-secondary"></i><strong>Auteur :</strong> {{ projet.auteurNom }}</li>
              <li *ngIf="projet.encadrant"><i class="bi bi-mortarboard me-2 text-secondary"></i><strong>Encadrant :</strong> {{ projet.encadrant }}</li>
              <li *ngIf="projet.domaine"><i class="bi bi-tag me-2 text-secondary"></i><strong>Domaine :</strong> {{ projet.domaine }}</li>
              <li *ngIf="projet.ville"><i class="bi bi-geo-alt me-2 text-secondary"></i><strong>Ville :</strong> {{ projet.ville }}</li>
              <li *ngIf="projet.ressourcesRequises"><strong>Ressources :</strong> {{ projet.ressourcesRequises }}</li>
              <li *ngIf="projet.descriptionComplexite"><strong>Complexité :</strong> {{ projet.descriptionComplexite }}</li>
              <li *ngIf="projet.datePublication"><i class="bi bi-calendar-check me-2 text-secondary"></i><strong>Publié le :</strong> {{ projet.datePublication | date:'dd/MM/yyyy' }}</li>
            </ul>
          </aside>

          <aside class="fr-card p-4" *ngIf="projet.contactEmail || projet.contactTelephone">
            <h2 class="h6 fw-bold mb-3">Contact auteur</h2>
            <p class="small text-secondary mb-2">Coordonnées affichées avec l’accord de l’auteur.</p>
            <div class="small mb-1" *ngIf="projet.contactEmail">
              <i class="bi bi-envelope me-2"></i><a [href]="'mailto:' + projet.contactEmail">{{ projet.contactEmail }}</a>
            </div>
            <div class="small" *ngIf="projet.contactTelephone">
              <i class="bi bi-telephone me-2"></i>{{ projet.contactTelephone }}
            </div>
          </aside>
        </div>
      </div>
    </div>
  `
})
export class ProjetDetailComponent implements OnInit {
  projet?: Projet;
  loading = true;
  error = '';

  constructor(private route: ActivatedRoute, private projetService: ProjetService) {}

  ngOnInit(): void {
    const id = Number(this.route.snapshot.paramMap.get('id'));
    if (!id) { this.error = 'Identifiant invalide'; this.loading = false; return; }
    this.projetService.consulterPublie(id).subscribe({
      next: (p) => { this.projet = p; this.loading = false; },
      error: (err) => { this.error = err.message || 'Projet introuvable'; this.loading = false; }
    });
  }

  pdfUrl(id: number): string { return this.projetService.pdfUrl(id); }
  partager(): void {
    if (!this.projet) return;
    const url = `${window.location.origin}/projets/${this.projet.id}`;
    WhatsappUtil.share(`Projet FasoRelais (${this.projet.type}) : ${this.projet.titre}`, url);
  }
}
