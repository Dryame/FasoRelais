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
