package com.fasorelais.api.besoin.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public class BesoinDepotRequest {

    @NotBlank(message = "Le titre du besoin est obligatoire")
    @Size(max = 200)
    private String titre;

    @NotBlank(message = "La description du problème est obligatoire")
    private String probleme;

    @Size(max = 150)
    private String lieu;

    private String contraintes;

    @NotBlank(message = "Le nom de la structure est obligatoire")
    @Size(max = 180)
    private String structureNom;

    @NotBlank(message = "Le type de structure est obligatoire (PME, commune, association, coopérative...)")
    @Size(max = 60)
    private String structureType;

    @Size(max = 100)
    private String structureVille;

    @Size(max = 180)
    private String structureContact;

    private boolean consentementAffichageCoordonnees = false;

    public String getTitre() { return titre; }
    public void setTitre(String titre) { this.titre = titre; }
    public String getProbleme() { return probleme; }
    public void setProbleme(String probleme) { this.probleme = probleme; }
    public String getLieu() { return lieu; }
    public void setLieu(String lieu) { this.lieu = lieu; }
    public String getContraintes() { return contraintes; }
    public void setContraintes(String contraintes) { this.contraintes = contraintes; }
    public String getStructureNom() { return structureNom; }
    public void setStructureNom(String structureNom) { this.structureNom = structureNom; }
    public String getStructureType() { return structureType; }
    public void setStructureType(String structureType) { this.structureType = structureType; }
    public String getStructureVille() { return structureVille; }
    public void setStructureVille(String structureVille) { this.structureVille = structureVille; }
    public String getStructureContact() { return structureContact; }
    public void setStructureContact(String structureContact) { this.structureContact = structureContact; }
    public boolean isConsentementAffichageCoordonnees() { return consentementAffichageCoordonnees; }
    public void setConsentementAffichageCoordonnees(boolean c) { this.consentementAffichageCoordonnees = c; }
}
