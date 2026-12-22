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
