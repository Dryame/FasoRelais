package com.fasorelais.api.besoin;
import com.fasorelais.api.structure.Structure;
import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "besoin")
public class Besoin {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(nullable = false, length = 200) private String titre;
    @Column(nullable = false, columnDefinition = "TEXT") private String probleme;
    @Column(length = 150) private String lieu;
    @Column(columnDefinition = "TEXT") private String contraintes;
    @Column(name = "axe_souverainete", length = 120) private String axeSouverainete;
    @Column(nullable = false, length = 40) private String statut = BesoinStatut.EN_ATTENTE.name();
    @Column(name = "code_suivi", unique = true, length = 60) private String codeSuivi;
    @ManyToOne(fetch = FetchType.LAZY) @JoinColumn(name = "structure_id") private Structure structure;
    @Column(name = "date_creation", nullable = false) private LocalDateTime dateCreation = LocalDateTime.now();
    @Column(name = "date_verification") private LocalDateTime dateVerification;
    public Long getId(){return id;} public void setId(Long id){this.id=id;}
    public String getTitre(){return titre;} public void setTitre(String t){this.titre=t;}
    public String getProbleme(){return probleme;} public void setProbleme(String p){this.probleme=p;}
    public String getLieu(){return lieu;} public void setLieu(String l){this.lieu=l;}
    public String getContraintes(){return contraintes;} public void setContraintes(String c){this.contraintes=c;}
    public String getAxeSouverainete(){return axeSouverainete;} public void setAxeSouverainete(String a){this.axeSouverainete=a;}
    public String getStatut(){return statut;} public void setStatut(String s){this.statut=s;}
    public String getCodeSuivi(){return codeSuivi;} public void setCodeSuivi(String c){this.codeSuivi=c;}
    public Structure getStructure(){return structure;} public void setStructure(Structure s){this.structure=s;}
    public LocalDateTime getDateCreation(){return dateCreation;} public void setDateCreation(LocalDateTime d){this.dateCreation=d;}
    public LocalDateTime getDateVerification(){return dateVerification;} public void setDateVerification(LocalDateTime d){this.dateVerification=d;}
}
