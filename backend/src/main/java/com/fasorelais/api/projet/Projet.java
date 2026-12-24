package com.fasorelais.api.projet;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "projet")
public class Projet {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(nullable = false, length = 200) private String titre;
    @Column(nullable = false, length = 30) private String type;
    @Column(columnDefinition = "TEXT") private String resume;
    private Integer annee;
    @Column(length = 120) private String domaine;
    @Column(length = 180) private String specialite;
    @Column(length = 100) private String ville;
    @Column(name = "chemin_pdf", length = 500) private String cheminPdf;
    @Column(name = "taille_pdf") private Long taillePdf;
    @Column(name = "hash_document", length = 128) private String hashDocument;
    @Column(name = "signature_ed25519", length = 512) private String signatureEd25519;
    @Column(nullable = false, length = 40) private String statut = ProjetStatut.EN_ATTENTE.name();
    @Column(name = "auteur_nom", nullable = false, length = 180) private String auteurNom;
    @Column(name = "auteur_email", length = 180) private String auteurEmail;
    @Column(name = "auteur_telephone", length = 40) private String auteurTelephone;
    @Column(length = 180) private String encadrant;
    @Column(name = "consentement_contact", nullable = false) private boolean consentementContact = false;
    @Column(name = "date_creation", nullable = false) private LocalDateTime dateCreation = LocalDateTime.now();
    @Column(name = "date_publication") private LocalDateTime datePublication;
    @Column(name = "niveau_complexite", nullable = false, length = 30) private String niveauComplexite = "INTERMEDIAIRE";
    @Column(name = "ressources_requises", length = 200) private String ressourcesRequises;
    @Column(name = "description_complexite", columnDefinition = "TEXT") private String descriptionComplexite;
    @Column(name = "image_couverture", length = 500) private String imageCouverture;

    public Long getId() { return id; } public void setId(Long id) { this.id = id; }
    public String getTitre() { return titre; } public void setTitre(String titre) { this.titre = titre; }
    public String getType() { return type; } public void setType(String type) { this.type = type; }
    public String getResume() { return resume; } public void setResume(String resume) { this.resume = resume; }
    public Integer getAnnee() { return annee; } public void setAnnee(Integer annee) { this.annee = annee; }
    public String getDomaine() { return domaine; } public void setDomaine(String domaine) { this.domaine = domaine; }
    public String getSpecialite() { return specialite; } public void setSpecialite(String specialite) { this.specialite = specialite; }
    public String getVille() { return ville; } public void setVille(String ville) { this.ville = ville; }
    public String getCheminPdf() { return cheminPdf; } public void setCheminPdf(String cheminPdf) { this.cheminPdf = cheminPdf; }
    public Long getTaillePdf() { return taillePdf; } public void setTaillePdf(Long taillePdf) { this.taillePdf = taillePdf; }
    public String getHashDocument() { return hashDocument; } public void setHashDocument(String hashDocument) { this.hashDocument = hashDocument; }
    public String getSignatureEd25519() { return signatureEd25519; } public void setSignatureEd25519(String signatureEd25519) { this.signatureEd25519 = signatureEd25519; }
    public String getStatut() { return statut; } public void setStatut(String statut) { this.statut = statut; }
    public String getAuteurNom() { return auteurNom; } public void setAuteurNom(String auteurNom) { this.auteurNom = auteurNom; }
    public String getAuteurEmail() { return auteurEmail; } public void setAuteurEmail(String auteurEmail) { this.auteurEmail = auteurEmail; }
    public String getAuteurTelephone() { return auteurTelephone; } public void setAuteurTelephone(String auteurTelephone) { this.auteurTelephone = auteurTelephone; }
    public String getEncadrant() { return encadrant; } public void setEncadrant(String encadrant) { this.encadrant = encadrant; }
    public boolean isConsentementContact() { return consentementContact; } public void setConsentementContact(boolean consentementContact) { this.consentementContact = consentementContact; }
    public LocalDateTime getDateCreation() { return dateCreation; } public void setDateCreation(LocalDateTime dateCreation) { this.dateCreation = dateCreation; }
    public LocalDateTime getDatePublication() { return datePublication; } public void setDatePublication(LocalDateTime datePublication) { this.datePublication = datePublication; }
    public String getNiveauComplexite() { return niveauComplexite; } public void setNiveauComplexite(String niveauComplexite) { this.niveauComplexite = niveauComplexite; }
    public String getRessourcesRequises() { return ressourcesRequises; } public void setRessourcesRequises(String ressourcesRequises) { this.ressourcesRequises = ressourcesRequises; }
    public String getDescriptionComplexite() { return descriptionComplexite; } public void setDescriptionComplexite(String descriptionComplexite) { this.descriptionComplexite = descriptionComplexite; }
    public String getImageCouverture() { return imageCouverture; } public void setImageCouverture(String imageCouverture) { this.imageCouverture = imageCouverture; }
}
