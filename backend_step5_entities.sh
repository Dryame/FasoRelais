#!/usr/bin/env bash
set -euo pipefail

BASE="backend/src/main/java/com/fasorelais/api"
mkdir -p "$BASE"/{config,admin,structure,besoin,projet}

echo "==> Étape 5 : Création des entités JPA, enums et repositories"

# ------------------------------------------------------------
# 1. Config stockage
# ------------------------------------------------------------
cat << 'JAVA' > "$BASE/config/StorageProperties.java"
package com.fasorelais.api.config;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

@Component
@ConfigurationProperties(prefix = "app.storage")
public class StorageProperties {
    private String pdfDir = "./uploads/pdf";

    public String getPdfDir() { return pdfDir; }
    public void setPdfDir(String pdfDir) { this.pdfDir = pdfDir; }
}
JAVA

# ------------------------------------------------------------
# 2. Module Admin
# ------------------------------------------------------------
cat << 'JAVA' > "$BASE/admin/AdminUtilisateur.java"
package com.fasorelais.api.admin;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "admin_utilisateur")
public class AdminUtilisateur {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 120)
    private String nom;

    @Column(nullable = false, unique = true, length = 180)
    private String email;

    @Column(name = "mot_de_passe_hache", nullable = false, length = 255)
    private String motDePasseHache;

    @Column(nullable = false, length = 30)
    private String role = "ADMIN";

    @Column(name = "date_creation", nullable = false)
    private LocalDateTime dateCreation = LocalDateTime.now();

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getMotDePasseHache() { return motDePasseHache; }
    public void setMotDePasseHache(String motDePasseHache) { this.motDePasseHache = motDePasseHache; }
    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }
    public LocalDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(LocalDateTime dateCreation) { this.dateCreation = dateCreation; }
}
JAVA

cat << 'JAVA' > "$BASE/admin/AdminUtilisateurRepository.java"
package com.fasorelais.api.admin;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface AdminUtilisateurRepository extends JpaRepository<AdminUtilisateur, Long> {
    Optional<AdminUtilisateur> findByEmail(String email);
}
JAVA

cat << 'JAVA' > "$BASE/admin/JournalValidation.java"
package com.fasorelais.api.admin;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "journal_validation")
public class JournalValidation {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "type_element", nullable = false, length = 30)
    private String typeElement;

    @Column(name = "id_element", nullable = false)
    private Long idElement;

    @Column(nullable = false, length = 30)
    private String action;

    @Column(columnDefinition = "TEXT")
    private String motif;

    @Column(name = "admin_id")
    private Long adminId;

    @Column(name = "date_action", nullable = false)
    private LocalDateTime dateAction = LocalDateTime.now();

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getTypeElement() { return typeElement; }
    public void setTypeElement(String typeElement) { this.typeElement = typeElement; }
    public Long getIdElement() { return idElement; }
    public void setIdElement(Long idElement) { this.idElement = idElement; }
    public String getAction() { return action; }
    public void setAction(String action) { this.action = action; }
    public String getMotif() { return motif; }
    public void setMotif(String motif) { this.motif = motif; }
    public Long getAdminId() { return adminId; }
    public void setAdminId(Long adminId) { this.adminId = adminId; }
    public LocalDateTime getDateAction() { return dateAction; }
    public void setDateAction(LocalDateTime dateAction) { this.dateAction = dateAction; }
}
JAVA

cat << 'JAVA' > "$BASE/admin/JournalValidationRepository.java"
package com.fasorelais.api.admin;

import org.springframework.data.jpa.repository.JpaRepository;

public interface JournalValidationRepository extends JpaRepository<JournalValidation, Long> {}
JAVA

# ------------------------------------------------------------
# 3. Module Structure
# ------------------------------------------------------------
cat << 'JAVA' > "$BASE/structure/Structure.java"
package com.fasorelais.api.structure;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "structure")
public class Structure {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 180)
    private String nom;

    @Column(nullable = false, length = 60)
    private String type;

    @Column(length = 100)
    private String ville;

    @Column(length = 180)
    private String contact;

    @Column(name = "consentement_affichage_coordonnees", nullable = false)
    private boolean consentementAffichageCoordonnees = false;

    @Column(name = "date_creation", nullable = false)
    private LocalDateTime dateCreation = LocalDateTime.now();

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    public String getVille() { return ville; }
    public void setVille(String ville) { this.ville = ville; }
    public String getContact() { return contact; }
    public void setContact(String contact) { this.contact = contact; }
    public boolean isConsentementAffichageCoordonnees() { return consentementAffichageCoordonnees; }
    public void setConsentementAffichageCoordonnees(boolean consentementAffichageCoordonnees) {
        this.consentementAffichageCoordonnees = consentementAffichageCoordonnees;
    }
    public LocalDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(LocalDateTime dateCreation) { this.dateCreation = dateCreation; }
}
JAVA

cat << 'JAVA' > "$BASE/structure/StructureRepository.java"
package com.fasorelais.api.structure;

import org.springframework.data.jpa.repository.JpaRepository;

public interface StructureRepository extends JpaRepository<Structure, Long> {}
JAVA

# ------------------------------------------------------------
# 4. Module Besoin
# ------------------------------------------------------------
cat << 'JAVA' > "$BASE/besoin/BesoinStatut.java"
package com.fasorelais.api.besoin;

public enum BesoinStatut {
    EN_ATTENTE,
    VERIFIE_OUVERT,
    REFUSE
}
JAVA

cat << 'JAVA' > "$BASE/besoin/Besoin.java"
package com.fasorelais.api.besoin;

import com.fasorelais.api.structure.Structure;
import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "besoin")
public class Besoin {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 200)
    private String titre;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String probleme;

    @Column(length = 150)
    private String lieu;

    @Column(columnDefinition = "TEXT")
    private String contraintes;

    @Column(nullable = false, length = 40)
    private String statut = BesoinStatut.EN_ATTENTE.name();

    @Column(name = "code_suivi", unique = true, length = 60)
    private String codeSuivi;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "structure_id")
    private Structure structure;

    @Column(name = "date_creation", nullable = false)
    private LocalDateTime dateCreation = LocalDateTime.now();

    @Column(name = "date_verification")
    private LocalDateTime dateVerification;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getTitre() { return titre; }
    public void setTitre(String titre) { this.titre = titre; }
    public String getProbleme() { return probleme; }
    public void setProbleme(String probleme) { this.probleme = probleme; }
    public String getLieu() { return lieu; }
    public void setLieu(String lieu) { this.lieu = lieu; }
    public String getContraintes() { return contraintes; }
    public void setContraintes(String contraintes) { this.contraintes = contraintes; }
    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }
    public String getCodeSuivi() { return codeSuivi; }
    public void setCodeSuivi(String codeSuivi) { this.codeSuivi = codeSuivi; }
    public Structure getStructure() { return structure; }
    public void setStructure(Structure structure) { this.structure = structure; }
    public LocalDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(LocalDateTime dateCreation) { this.dateCreation = dateCreation; }
    public LocalDateTime getDateVerification() { return dateVerification; }
    public void setDateVerification(LocalDateTime dateVerification) { this.dateVerification = dateVerification; }
}
JAVA

cat << 'JAVA' > "$BASE/besoin/BesoinRepository.java"
package com.fasorelais.api.besoin;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface BesoinRepository extends JpaRepository<Besoin, Long> {
    Page<Besoin> findByStatut(String statut, Pageable pageable);
}
JAVA

# ------------------------------------------------------------
# 5. Module Projet
# ------------------------------------------------------------
cat << 'JAVA' > "$BASE/projet/ProjetType.java"
package com.fasorelais.api.projet;

public enum ProjetType {
    PFE,
    PFA,
    RECHERCHE
}
JAVA

cat << 'JAVA' > "$BASE/projet/ProjetStatut.java"
package com.fasorelais.api.projet;

public enum ProjetStatut {
    EN_ATTENTE,
    PUBLIE,
    REFUSE
}
JAVA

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
}
JAVA

cat << 'JAVA' > "$BASE/projet/ProjetRepository.java"
package com.fasorelais.api.projet;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ProjetRepository extends JpaRepository<Projet, Long> {
    Page<Projet> findByStatut(String statut, Pageable pageable);
}
JAVA

echo "==> Fichiers Java créés."

# Nettoyage des .gitkeep devenus inutiles dans les dossiers remplis
find "$BASE" -name ".gitkeep" -delete

echo "==> Compilation + validation du schéma JPA (ddl-auto=validate)..."
(cd backend && mvn -q -DskipTests package)

JAR="backend/target/api-0.0.1-SNAPSHOT.jar"
java -jar "$JAR" --spring.main.web-application-type=none

echo ""
echo "==> Étape 5 terminée : entités validées contre le schéma PostgreSQL."
