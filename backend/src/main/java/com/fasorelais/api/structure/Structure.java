package com.fasorelais.api.structure;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "structure")
public class Structure {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(nullable = false, length = 180) private String nom;
    @Column(nullable = false, length = 60) private String type;
    @Column(length = 100) private String ville;
    @Column(length = 180) private String contact;
    @Column(name = "contact_chiffre", columnDefinition = "TEXT") private String contactChiffre;
    @Column(name = "consentement_affichage_coordonnees", nullable = false) private boolean consentementAffichageCoordonnees = false;
    @Column(name = "date_creation", nullable = false) private LocalDateTime dateCreation = LocalDateTime.now();

    public Long getId() { return id; } public void setId(Long id) { this.id = id; }
    public String getNom() { return nom; } public void setNom(String nom) { this.nom = nom; }
    public String getType() { return type; } public void setType(String type) { this.type = type; }
    public String getVille() { return ville; } public void setVille(String ville) { this.ville = ville; }
    public String getContact() { return contact; } public void setContact(String contact) { this.contact = contact; }
    public String getContactChiffre() { return contactChiffre; } public void setContactChiffre(String contactChiffre) { this.contactChiffre = contactChiffre; }
    public boolean isConsentementAffichageCoordonnees() { return consentementAffichageCoordonnees; }
    public void setConsentementAffichageCoordonnees(boolean consentementAffichageCoordonnees) { this.consentementAffichageCoordonnees = consentementAffichageCoordonnees; }
    public LocalDateTime getDateCreation() { return dateCreation; } public void setDateCreation(LocalDateTime dateCreation) { this.dateCreation = dateCreation; }
}
