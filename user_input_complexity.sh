#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
BASE="backend/src/main/java/com/fasorelais/api"
FE="frontend/src/app"

echo "==> 1. Migration Flyway V7 : colonnes ressources_requises + description_complexite"
MIG="backend/src/main/resources/db/migration/V7__complexite_saisie_utilisateur.sql"
cat << 'SQL' > "$MIG"
-- ============================================================
-- FasoRelais - Migration V7
-- Champs de complexité saisis librement par l'utilisateur
-- ============================================================

ALTER TABLE projet ADD COLUMN IF NOT EXISTS ressources_requises VARCHAR(200);
ALTER TABLE projet ADD COLUMN IF NOT EXISTS description_complexite TEXT;
SQL

echo "==> 2. Mise à jour Backend (Entité, DTO, Service)"

cat << 'JAVA' > "$BASE/projet/Projet.java"
package com.fasorelais.api.projet;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "projet")
public class Projet {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 200)
    private String titre;

    @Column(nullable = false, length = 30)
    private String type;

    @Column(columnDefinition = "TEXT")
    private String resume;

    private Integer annee;

    @Column(length = 120)
    private String domaine;

    @Column(length = 180)
    private String specialite;

    @Column(length = 100)
    private String ville;

    @Column(name = "chemin_pdf", length = 500)
    private String cheminPdf;

    @Column(name = "taille_pdf")
    private Long taillePdf;

    @Column(nullable = false, length = 40)
    private String statut = ProjetStatut.EN_ATTENTE.name();

    @Column(name = "auteur_nom", nullable = false, length = 180)
    private String auteurNom;

    @Column(name = "auteur_email", length = 180)
    private String auteurEmail;

    @Column(name = "auteur_telephone", length = 40)
    private String auteurTelephone;

    @Column(length = 180)
    private String encadrant;

    @Column(name = "consentement_contact", nullable = false)
    private boolean consentementContact = false;

    @Column(name = "date_creation", nullable = false)
    private LocalDateTime dateCreation = LocalDateTime.now();

    @Column(name = "date_publication")
    private LocalDateTime datePublication;

    @Column(name = "niveau_complexite", nullable = false, length = 30)
    private String niveauComplexite = "INTERMEDIAIRE";

    @Column(name = "ressources_requises", length = 200)
    private String ressourcesRequises;

    @Column(name = "description_complexite", columnDefinition = "TEXT")
    private String descriptionComplexite;

    @Column(name = "image_couverture", length = 500)
    private String imageCouverture;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getTitre() { return titre; }
    public void setTitre(String titre) { this.titre = titre; }
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    public String getResume() { return resume; }
    public void setResume(String resume) { this.resume = resume; }
    public Integer getAnnee() { return annee; }
    public void setAnnee(Integer annee) { this.annee = annee; }
    public String getDomaine() { return domaine; }
    public void setDomaine(String domaine) { this.domaine = domaine; }
    public String getSpecialite() { return specialite; }
    public void setSpecialite(String specialite) { this.specialite = specialite; }
    public String getVille() { return ville; }
    public void setVille(String ville) { this.ville = ville; }
    public String getCheminPdf() { return cheminPdf; }
    public void setCheminPdf(String cheminPdf) { this.cheminPdf = cheminPdf; }
    public Long getTaillePdf() { return taillePdf; }
    public void setTaillePdf(Long taillePdf) { this.taillePdf = taillePdf; }
    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }
    public String getAuteurNom() { return auteurNom; }
    public void setAuteurNom(String auteurNom) { this.auteurNom = auteurNom; }
    public String getAuteurEmail() { return auteurEmail; }
    public void setAuteurEmail(String auteurEmail) { this.auteurEmail = auteurEmail; }
    public String getAuteurTelephone() { return auteurTelephone; }
    public void setAuteurTelephone(String auteurTelephone) { this.auteurTelephone = auteurTelephone; }
    public String getEncadrant() { return encadrant; }
    public void setEncadrant(String encadrant) { this.encadrant = encadrant; }
    public boolean isConsentementContact() { return consentementContact; }
    public void setConsentementContact(boolean consentementContact) { this.consentementContact = consentementContact; }
    public LocalDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(LocalDateTime dateCreation) { this.dateCreation = dateCreation; }
    public LocalDateTime getDatePublication() { return datePublication; }
    public void setDatePublication(LocalDateTime datePublication) { this.datePublication = datePublication; }
    public String getNiveauComplexite() { return niveauComplexite; }
    public void setNiveauComplexite(String niveauComplexite) { this.niveauComplexite = niveauComplexite; }
    public String getRessourcesRequises() { return ressourcesRequises; }
    public void setRessourcesRequises(String ressourcesRequises) { this.ressourcesRequises = ressourcesRequises; }
    public String getDescriptionComplexite() { return descriptionComplexite; }
    public void setDescriptionComplexite(String descriptionComplexite) { this.descriptionComplexite = descriptionComplexite; }
    public String getImageCouverture() { return imageCouverture; }
    public void setImageCouverture(String imageCouverture) { this.imageCouverture = imageCouverture; }
}
JAVA

cat << 'JAVA' > "$BASE/projet/dto/ProjetDepotRequest.java"
package com.fasorelais.api.projet.dto;

import jakarta.validation.constraints.*;

public class ProjetDepotRequest {

    @NotBlank(message = "Le titre est obligatoire")
    @Size(max = 200)
    private String titre;

    @NotBlank(message = "Le type est obligatoire (PFE, PFA ou RECHERCHE)")
    @Pattern(regexp = "PFE|PFA|RECHERCHE", message = "Type invalide (PFE, PFA ou RECHERCHE)")
    private String type;

    private String resume;

    @Min(value = 2000, message = "Année invalide")
    @Max(value = 2100, message = "Année invalide")
    private Integer annee;

    @Size(max = 120)
    private String domaine;

    @Size(max = 180)
    private String specialite;

    @Size(max = 100)
    private String ville;

    @Pattern(regexp = "STANDARD|INTERMEDIAIRE|AVANCE|", message = "Niveau de complexité invalide")
    private String niveauComplexite;

    @Size(max = 200)
    private String ressourcesRequises;

    private String descriptionComplexite;

    @NotBlank(message = "Le nom de l'auteur est obligatoire")
    @Size(max = 180)
    private String auteurNom;

    @Email(message = "E-mail de l'auteur invalide")
    @Size(max = 180)
    private String auteurEmail;

    @Size(max = 40)
    private String auteurTelephone;

    @Size(max = 180)
    private String encadrant;

    @AssertTrue(message = "L'accord de diffusion et de contact est obligatoire")
    private boolean consentementContact;

    public String getTitre() { return titre; }
    public void setTitre(String titre) { this.titre = titre; }
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    public String getResume() { return resume; }
    public void setResume(String resume) { this.resume = resume; }
    public Integer getAnnee() { return annee; }
    public void setAnnee(Integer annee) { this.annee = annee; }
    public String getDomaine() { return domaine; }
    public void setDomaine(String domaine) { this.domaine = domaine; }
    public String getSpecialite() { return specialite; }
    public void setSpecialite(String specialite) { this.specialite = specialite; }
    public String getVille() { return ville; }
    public void setVille(String ville) { this.ville = ville; }
    public String getNiveauComplexite() { return niveauComplexite; }
    public void setNiveauComplexite(String niveauComplexite) { this.niveauComplexite = niveauComplexite; }
    public String getRessourcesRequises() { return ressourcesRequises; }
    public void setRessourcesRequises(String ressourcesRequises) { this.ressourcesRequises = ressourcesRequises; }
    public String getDescriptionComplexite() { return descriptionComplexite; }
    public void setDescriptionComplexite(String descriptionComplexite) { this.descriptionComplexite = descriptionComplexite; }
    public String getAuteurNom() { return auteurNom; }
    public void setAuteurNom(String auteurNom) { this.auteurNom = auteurNom; }
    public String getAuteurEmail() { return auteurEmail; }
    public void setAuteurEmail(String auteurEmail) { this.auteurEmail = auteurEmail; }
    public String getAuteurTelephone() { return auteurTelephone; }
    public void setAuteurTelephone(String auteurTelephone) { this.auteurTelephone = auteurTelephone; }
    public String getEncadrant() { return encadrant; }
    public void setEncadrant(String encadrant) { this.encadrant = encadrant; }
    public boolean isConsentementContact() { return consentementContact; }
    public void setConsentementContact(boolean consentementContact) { this.consentementContact = consentementContact; }
}
JAVA

cat << 'JAVA' > "$BASE/projet/dto/ProjetResponse.java"
package com.fasorelais.api.projet.dto;

import com.fasorelais.api.projet.Projet;

import java.time.LocalDateTime;

public record ProjetResponse(
        Long id,
        String titre,
        String type,
        String resume,
        Integer annee,
        String domaine,
        String specialite,
        String ville,
        Long taillePdf,
        boolean pdfDisponible,
        String pdfUrl,
        String statut,
        String auteurNom,
        String encadrant,
        String contactEmail,
        String contactTelephone,
        String niveauComplexite,
        String ressourcesRequises,
        String descriptionComplexite,
        String imageCouverture,
        LocalDateTime dateCreation,
        LocalDateTime datePublication
) {
    public static ProjetResponse from(Projet p) {
        boolean consent = p.isConsentementContact();
        return new ProjetResponse(
                p.getId(),
                p.getTitre(),
                p.getType(),
                p.getResume(),
                p.getAnnee(),
                p.getDomaine(),
                p.getSpecialite(),
                p.getVille(),
                p.getTaillePdf(),
                p.getCheminPdf() != null && !p.getCheminPdf().isBlank(),
                p.getCheminPdf() != null && !p.getCheminPdf().isBlank()
                        ? "/api/projets/" + p.getId() + "/pdf"
                        : null,
                p.getStatut(),
                p.getAuteurNom(),
                p.getEncadrant(),
                consent ? p.getAuteurEmail() : null,
                consent ? p.getAuteurTelephone() : null,
                p.getNiveauComplexite(),
                p.getRessourcesRequises(),
                p.getDescriptionComplexite(),
                p.getImageCouverture() != null && !p.getImageCouverture().isBlank()
                        ? p.getImageCouverture()
                        : "/assets/projets/default.svg",
                p.getDateCreation(),
                p.getDatePublication()
        );
    }
}
JAVA

# Mise à jour du service pour enregistrer ressourcesRequises et descriptionComplexite
cat << 'JAVA' > "$BASE/projet/ProjetService.java"
package com.fasorelais.api.projet;

import com.fasorelais.api.admin.AdminUtilisateur;
import com.fasorelais.api.admin.AdminUtilisateurRepository;
import com.fasorelais.api.admin.JournalValidation;
import com.fasorelais.api.admin.JournalValidationRepository;
import com.fasorelais.api.common.dto.PageResponse;
import com.fasorelais.api.common.exception.ResourceNotFoundException;
import com.fasorelais.api.common.exception.ValidationException;
import com.fasorelais.api.fichier.FichierService;
import com.fasorelais.api.projet.dto.ProjetDepotRequest;
import com.fasorelais.api.projet.dto.ProjetResponse;
import jakarta.persistence.criteria.Predicate;
import org.springframework.data.domain.*;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.nio.file.Path;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Service
public class ProjetService {

    private final ProjetRepository projetRepository;
    private final FichierService fichierService;
    private final JournalValidationRepository journalRepository;
    private final AdminUtilisateurRepository adminRepository;

    public ProjetService(ProjetRepository projetRepository,
                         FichierService fichierService,
                         JournalValidationRepository journalRepository,
                         AdminUtilisateurRepository adminRepository) {
        this.projetRepository = projetRepository;
        this.fichierService = fichierService;
        this.journalRepository = journalRepository;
        this.adminRepository = adminRepository;
    }

    @Transactional
    public ProjetResponse deposer(ProjetDepotRequest request, MultipartFile pdf) {
        FichierService.StoredPdf stored = fichierService.storePdf(pdf);
        try {
            Projet p = new Projet();
            p.setTitre(request.getTitre().trim());
            p.setType(request.getType());
            p.setResume(request.getResume());
            p.setAnnee(request.getAnnee());
            String domaine = (request.getDomaine() != null && !request.getDomaine().isBlank())
                    ? request.getDomaine().trim() : "Général";
            String niveau = (request.getNiveauComplexite() != null && !request.getNiveauComplexite().isBlank())
                    ? request.getNiveauComplexite().trim().toUpperCase() : "INTERMEDIAIRE";
            p.setDomaine(domaine);
            p.setSpecialite(request.getSpecialite());
            p.setNiveauComplexite(niveau);
            p.setRessourcesRequises(request.getRessourcesRequises());
            p.setDescriptionComplexite(request.getDescriptionComplexite());
            p.setImageCouverture(resolveImage(domaine, niveau));
            p.setVille(request.getVille());
            p.setAuteurNom(request.getAuteurNom().trim());
            p.setAuteurEmail(request.getAuteurEmail());
            p.setAuteurTelephone(request.getAuteurTelephone());
            p.setEncadrant(request.getEncadrant());
            p.setConsentementContact(request.isConsentementContact());
            p.setCheminPdf(stored.filename());
            p.setTaillePdf(stored.size());
            p.setStatut(ProjetStatut.EN_ATTENTE.name());
            Projet saved = projetRepository.save(p);
            return ProjetResponse.from(saved);
        } catch (RuntimeException e) {
            fichierService.deleteQuietly(stored.filename());
            throw e;
        }
    }

    private String resolveImage(String domaine, String niveau) {
        String d = domaine.toLowerCase();
        if (d.contains("offensive") || d.contains("red team")) return "/assets/projets/sec-offensive.svg";
        if (d.contains("défensive") || d.contains("defensive") || d.contains("soc") || d.contains("blue team")) return "/assets/projets/sec-defensive.svg";
        if (d.contains("forensique") || d.contains("incident")) return "/assets/projets/sec-forensic.svg";
        if (d.contains("cloud") || d.contains("devsecops")) return "/assets/projets/sec-cloud.svg";
        if (d.contains("blockchain") || d.contains("web3")) return "/assets/projets/sec-web3.svg";
        if (d.contains("grc") || d.contains("conformité") || d.contains("conformite")) return "/assets/projets/sec-grc.svg";
        if (d.contains("data science") || d.contains("ia")) return "/assets/projets/yc-01.svg";
        if (d.contains("iot")) return "/assets/projets/yc-09.svg";
        if (d.contains("web") || d.contains("mobile")) return "/assets/projets/yc-13.svg";
        if (d.contains("réseaux") || d.contains("reseaux")) return "/assets/projets/epo-02.svg";
        return "AVANCE".equalsIgnoreCase(niveau) ? "/assets/projets/sec-offensive.svg" : "/assets/projets/default.svg";
    }

    @Transactional(readOnly = true)
    public PageResponse<ProjetResponse> listerPublies(int page, int size, String q, String type,
                                                      String domaine, Integer annee, String ville,
                                                      String niveauComplexite, String specialite) {
        Pageable pageable = PageRequest.of(
                Math.max(page, 0),
                Math.min(Math.max(size, 1), 50),
                Sort.by(Sort.Direction.DESC, "datePublication", "id")
        );

        Specification<Projet> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            predicates.add(cb.equal(root.get("statut"), ProjetStatut.PUBLIE.name()));

            if (q != null && !q.isBlank()) {
                String like = "%" + q.trim().toLowerCase() + "%";
                predicates.add(cb.or(
                        cb.like(cb.lower(root.get("titre")), like),
                        cb.like(cb.lower(cb.coalesce(root.get("resume"), "")), like),
                        cb.like(cb.lower(cb.coalesce(root.get("domaine"), "")), like),
                        cb.like(cb.lower(cb.coalesce(root.get("specialite"), "")), like),
                        cb.like(cb.lower(root.get("auteurNom")), like),
                        cb.like(cb.lower(cb.coalesce(root.get("encadrant"), "")), like)
                ));
            }
            if (type != null && !type.isBlank()) {
                predicates.add(cb.equal(root.get("type"), type.trim().toUpperCase()));
            }
            if (domaine != null && !domaine.isBlank()) {
                predicates.add(cb.equal(cb.lower(cb.coalesce(root.get("domaine"), "")), domaine.trim().toLowerCase()));
            }
            if (specialite != null && !specialite.isBlank()) {
                predicates.add(cb.equal(cb.lower(cb.coalesce(root.get("specialite"), "")), specialite.trim().toLowerCase()));
            }
            if (annee != null) {
                predicates.add(cb.equal(root.get("annee"), annee));
            }
            if (ville != null && !ville.isBlank()) {
                predicates.add(cb.equal(cb.lower(cb.coalesce(root.get("ville"), "")), ville.trim().toLowerCase()));
            }
            if (niveauComplexite != null && !niveauComplexite.isBlank()) {
                predicates.add(cb.equal(root.get("niveauComplexite"), niveauComplexite.trim().toUpperCase()));
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };

        Page<Projet> result = projetRepository.findAll(spec, pageable);
        return PageResponse.from(result, ProjetResponse::from);
    }

    @Transactional(readOnly = true)
    public ProjetResponse consulterPublie(Long id) {
        Projet p = projetRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Projet introuvable"));
        if (!ProjetStatut.PUBLIE.name().equals(p.getStatut())) {
            throw new ResourceNotFoundException("Projet non publié");
        }
        return ProjetResponse.from(p);
    }

    @Transactional(readOnly = true)
    public Path chargerPdfPublie(Long id) {
        Projet p = projetRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Projet introuvable"));
        if (!ProjetStatut.PUBLIE.name().equals(p.getStatut()) || p.getCheminPdf() == null) {
            throw new ResourceNotFoundException("PDF indisponible");
        }
        return fichierService.resolve(p.getCheminPdf());
    }

    @Transactional(readOnly = true)
    public PageResponse<ProjetResponse> listerEnAttente(int page, int size) {
        Pageable pageable = PageRequest.of(
                Math.max(page, 0),
                Math.min(Math.max(size, 1), 50),
                Sort.by(Sort.Direction.ASC, "dateCreation", "id")
        );
        Page<Projet> result = projetRepository.findByStatut(ProjetStatut.EN_ATTENTE.name(), pageable);
        return PageResponse.from(result, ProjetResponse::from);
    }

    @Transactional
    public ProjetResponse valider(Long id, String adminEmail) {
        Projet p = projetRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Projet introuvable"));
        if (!ProjetStatut.EN_ATTENTE.name().equals(p.getStatut())) {
            throw new ValidationException("Seul un projet EN_ATTENTE peut être validé.");
        }
        p.setStatut(ProjetStatut.PUBLIE.name());
        p.setDatePublication(LocalDateTime.now());
        projetRepository.save(p);
        enregistrerJournal("PROJET", p.getId(), "VALIDE", null, adminEmail);
        return ProjetResponse.from(p);
    }

    @Transactional
    public ProjetResponse refuser(Long id, String motif, String adminEmail) {
        if (motif == null || motif.isBlank()) {
            throw new ValidationException("Le motif de refus est obligatoire.");
        }
        Projet p = projetRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Projet introuvable"));
        if (!ProjetStatut.EN_ATTENTE.name().equals(p.getStatut())) {
            throw new ValidationException("Seul un projet EN_ATTENTE peut être refusé.");
        }
        p.setStatut(ProjetStatut.REFUSE.name());
        projetRepository.save(p);
        enregistrerJournal("PROJET", p.getId(), "REFUSE", motif.trim(), adminEmail);
        return ProjetResponse.from(p);
    }

    private void enregistrerJournal(String typeElement, Long idElement, String action, String motif, String adminEmail) {
        AdminUtilisateur admin = adminRepository.findByEmail(adminEmail)
                .orElseThrow(() -> new ValidationException("Administrateur introuvable."));
        JournalValidation j = new JournalValidation();
        j.setTypeElement(typeElement);
        j.setIdElement(idElement);
        j.setAction(action);
        j.setMotif(motif);
        j.setAdminId(admin.getId());
        journalRepository.save(j);
    }
}
JAVA

echo "==> 3. Application Flyway V7 + compilation"
(cd backend && mvn -q -DskipTests package)
java -jar backend/target/api-0.0.1-SNAPSHOT.jar --spring.main.web-application-type=none >/dev/null

echo "==> 4. Frontend : modèle Projet + formulaire /depot (saisie libre)"

cat << 'TS' > "$FE/core/models/projet.model.ts"
export interface Projet {
  id: number;
  titre: string;
  type: 'PFE' | 'PFA' | 'RECHERCHE' | string;
  resume?: string | null;
  annee?: number | null;
  domaine?: string | null;
  specialite?: string | null;
  ville?: string | null;
  taillePdf?: number | null;
  pdfDisponible: boolean;
  pdfUrl?: string | null;
  statut: string;
  auteurNom: string;
  encadrant?: string | null;
  contactEmail?: string | null;
  contactTelephone?: string | null;
  niveauComplexite?: 'STANDARD' | 'INTERMEDIAIRE' | 'AVANCE' | string | null;
  ressourcesRequises?: string | null;
  descriptionComplexite?: string | null;
  imageCouverture?: string | null;
  dateCreation?: string | null;
  datePublication?: string | null;
}
TS

cat << 'TS' > "$FE/features/depot/depot.component.ts"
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
TS

echo "==> 5. Affichage sur la fiche projet + Admin"
sed -i 's|{{ projet.ville }}|{{ projet.ville }}</li>\n              <li *ngIf="projet.ressourcesRequises"><strong>Ressources :</strong> {{ projet.ressourcesRequises }}</li>\n              <li *ngIf="projet.descriptionComplexite"><strong>Complexité :</strong> {{ projet.descriptionComplexite }}|' "$FE/features/projet-detail/projet-detail.component.ts" || true

echo "==> 6. Build Angular"
(cd frontend && npm run build)

echo ""
echo "=================================================================="
echo "TERMINÉ : Les informations de complexité (RAM, multi-services, multi-VM,"
echo "Cloud, Red-Blue...) sont désormais saisies librement par l'utilisateur."
echo "=================================================================="
