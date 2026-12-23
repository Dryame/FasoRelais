package com.fasorelais.api.besoin.dto;
import jakarta.validation.constraints.*;
public class BesoinDepotRequest {
  @NotBlank @Size(max=200) private String titre;
  @NotBlank private String probleme;
  @Size(max=150) private String lieu;
  private String contraintes;
  @Size(max=120) private String axeSouverainete;
  @NotBlank @Size(max=180) private String structureNom;
  @NotBlank @Size(max=60) private String structureType;
  @Size(max=100) private String structureVille;
  @Size(max=180) private String structureContact;
  private boolean consentementAffichageCoordonnees=false;
  public String getTitre(){return titre;} public void setTitre(String v){titre=v;}
  public String getProbleme(){return probleme;} public void setProbleme(String v){probleme=v;}
  public String getLieu(){return lieu;} public void setLieu(String v){lieu=v;}
  public String getContraintes(){return contraintes;} public void setContraintes(String v){contraintes=v;}
  public String getAxeSouverainete(){return axeSouverainete;} public void setAxeSouverainete(String v){axeSouverainete=v;}
  public String getStructureNom(){return structureNom;} public void setStructureNom(String v){structureNom=v;}
  public String getStructureType(){return structureType;} public void setStructureType(String v){structureType=v;}
  public String getStructureVille(){return structureVille;} public void setStructureVille(String v){structureVille=v;}
  public String getStructureContact(){return structureContact;} public void setStructureContact(String v){structureContact=v;}
  public boolean isConsentementAffichageCoordonnees(){return consentementAffichageCoordonnees;}
  public void setConsentementAffichageCoordonnees(boolean v){consentementAffichageCoordonnees=v;}
}
