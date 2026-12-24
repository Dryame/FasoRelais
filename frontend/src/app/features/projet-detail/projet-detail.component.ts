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
        <a routerLink="/catalogue" class="small text-decoration-none text-secondary"><i class="bi bi-arrow-left me-1"></i>Retour au catalogue PFE</a>
      </div>
      <div *ngIf="loading" class="alert alert-light border text-center">Chargement de la fiche...</div>
      <div *ngIf="error" class="alert alert-danger">{{ error }}</div>

      <div class="row g-4" *ngIf="projet">
        <div class="col-12 col-lg-8">
          <article class="editorial-card p-0">
            <div class="editorial-card-media" style="height:190px;" [style.background-image]="bannerBg(projet)">
              <div class="d-flex justify-content-between align-items-center">
                <span class="editorial-pfe-badge"><i class="bi bi-patch-check-fill"></i> {{ complexityLabel(projet.niveauComplexite) }}</span>
                <span class="editorial-complexity-tag" *ngIf="projet.annee">Année {{ projet.annee }}</span>
              </div>
              <div class="editorial-complexity-tag"><i class="bi bi-bookmark-fill"></i> {{ projet.specialite || projet.domaine || 'Projet PFE' }}</div>
            </div>
            <div class="editorial-card-body p-4">
              <h1 class="h4 fw-bold text-white mb-3">{{ projet.titre }}</h1>
              <div class="need-problem-box mb-4" *ngIf="projet.resume">
                <div class="fw-semibold mb-1 small text-uppercase text-warning">Résumé</div>
                <p class="mb-0" style="white-space: pre-line">{{ projet.resume }}</p>
              </div>
              <div class="d-flex flex-wrap gap-2">
                <a *ngIf="projet.pdfDisponible && projet.pdfUrl" [href]="pdfUrl(projet.id)" target="_blank" rel="noopener" class="editorial-btn-primary" style="flex:initial; padding:0.6rem 1.2rem;">
                  <i class="bi bi-file-earmark-pdf me-1"></i>Ouvrir le PDF <span *ngIf="projet.taillePdf">({{ projet.taillePdf | fileSize }})</span>
                </a>
                <button type="button" class="btn btn-outline-light btn-sm rounded-pill px-3" (click)="partager()"><i class="bi bi-whatsapp me-1"></i>Partager sur WhatsApp</button>
              </div>
            </div>
          </article>
        </div>
        <div class="col-12 col-lg-4">
          <aside class="fr-card p-4 mb-3">
            <h2 class="h6 fw-bold mb-3">Informations clés</h2>
            <ul class="list-unstyled d-grid gap-2 mb-0 small">
              <li><i class="bi bi-person me-2 text-warning"></i><strong>Auteur :</strong> {{ projet.auteurNom }}</li>
              <li *ngIf="projet.encadrant"><i class="bi bi-mortarboard me-2 text-warning"></i><strong>Encadrant :</strong> {{ projet.encadrant }}</li>
              <li *ngIf="projet.domaine"><i class="bi bi-tag me-2 text-warning"></i><strong>Domaine :</strong> {{ projet.domaine }}</li>
              <li *ngIf="projet.ville"><i class="bi bi-geo-alt me-2 text-warning"></i><strong>Ville :</strong> {{ projet.ville }}</li>
              <li *ngIf="projet.ressourcesRequises"><i class="bi bi-cpu me-2 text-warning"></i><strong>Ressources :</strong> {{ projet.ressourcesRequises }}</li>
              <li *ngIf="projet.descriptionComplexite"><i class="bi bi-bar-chart me-2 text-warning"></i><strong>Complexité :</strong> {{ projet.descriptionComplexite }}</li>
            </ul>
          </aside>
          <aside class="fr-card p-4" *ngIf="projet.contactEmail || projet.contactTelephone">
            <h2 class="h6 fw-bold mb-3">Contact auteur</h2>
            <div class="small mb-1" *ngIf="projet.contactEmail"><i class="bi bi-envelope me-2"></i><a [href]="'mailto:' + projet.contactEmail">{{ projet.contactEmail }}</a></div>
            <div class="small" *ngIf="projet.contactTelephone"><i class="bi bi-telephone me-2"></i>{{ projet.contactTelephone }}</div>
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
  bannerBg(p: Projet): string {
    const img = p.imageCouverture || '/assets/projets/default.svg';
    return `linear-gradient(180deg, rgba(13,15,14,0.15) 0%, rgba(13,15,14,0.85) 100%), url('${img}')`;
  }
  complexityLabel(niveau?: string | null): string {
    switch ((niveau || '').toUpperCase()) {
      case 'STANDARD': return 'PFE · Standard';
      case 'AVANCE': return 'PFE · Avancé';
      default: return 'PFE · Intermédiaire';
    }
  }
  pdfUrl(id: number): string { return this.projetService.pdfUrl(id); }
  partager(): void {
    if (!this.projet) return;
    WhatsappUtil.share(`Projet PFE FasoRelais : ${this.projet.titre}`, `${window.location.origin}/projets/${this.projet.id}`);
  }
}
