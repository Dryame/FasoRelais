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
