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
import com.fasorelais.api.security.AsymmetricCryptoService;
import jakarta.persistence.criteria.Predicate;
import org.springframework.data.domain.*;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.nio.file.Files;
import java.nio.file.Path;
import java.security.MessageDigest;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Base64;
import java.util.List;

@Service
public class ProjetService {

    private final ProjetRepository projetRepository;
    private final FichierService fichierService;
    private final JournalValidationRepository journalRepository;
    private final AdminUtilisateurRepository adminRepository;
    private final AsymmetricCryptoService crypto;

    public ProjetService(ProjetRepository projetRepository, FichierService fichierService,
                         JournalValidationRepository journalRepository,
                         AdminUtilisateurRepository adminRepository,
                         AsymmetricCryptoService crypto) {
        this.projetRepository = projetRepository;
        this.fichierService = fichierService;
        this.journalRepository = journalRepository;
        this.adminRepository = adminRepository;
        this.crypto = crypto;
    }

    @Transactional
    public ProjetResponse deposer(ProjetDepotRequest request, MultipartFile pdf) {
        FichierService.StoredPdf stored = fichierService.storePdf(pdf);
        try {
            Path storedPath = fichierService.resolve(stored.filename());
            byte[] fileBytes = Files.readAllBytes(storedPath);
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(fileBytes);
            String hashHex = Base64.getEncoder().encodeToString(digest);
            String signature = Base64.getEncoder().encodeToString(crypto.signEd25519(digest));

            Projet p = new Projet();
            p.setTitre(request.getTitre().trim());
            p.setType(request.getType());
            p.setResume(request.getResume());
            p.setAnnee(request.getAnnee());
            p.setDomaine((request.getDomaine() != null && !request.getDomaine().isBlank()) ? request.getDomaine().trim() : "Général");
            p.setSpecialite(request.getSpecialite());
            p.setNiveauComplexite((request.getNiveauComplexite() != null && !request.getNiveauComplexite().isBlank()) ? request.getNiveauComplexite().trim().toUpperCase() : "INTERMEDIAIRE");
            p.setRessourcesRequises(request.getRessourcesRequises());
            p.setDescriptionComplexite(request.getDescriptionComplexite());
            p.setImageCouverture(resolveImage(p.getDomaine(), p.getNiveauComplexite()));
            p.setVille(request.getVille());
            p.setAuteurNom(request.getAuteurNom().trim());
            p.setAuteurEmail(request.getAuteurEmail());
            p.setAuteurTelephone(request.getAuteurTelephone());
            p.setEncadrant(request.getEncadrant());
            p.setConsentementContact(request.isConsentementContact());
            p.setCheminPdf(stored.filename());
            p.setTaillePdf(stored.size());
            p.setHashDocument(hashHex);
            p.setSignatureEd25519(signature);
            p.setStatut(ProjetStatut.EN_ATTENTE.name());
            Projet saved = projetRepository.save(p);
            return ProjetResponse.from(saved);
        } catch (RuntimeException e) {
            fichierService.deleteQuietly(stored.filename());
            throw e;
        } catch (Exception e) {
            fichierService.deleteQuietly(stored.filename());
            throw new IllegalStateException("Erreur signature PDF", e);
        }
    }

    public boolean verifierSignaturePdf(Long id) {
        Projet p = projetRepository.findById(id).orElseThrow(() -> new ResourceNotFoundException("Projet introuvable"));
        if (p.getCheminPdf() == null || p.getSignatureEd25519() == null || p.getHashDocument() == null) return false;
        try {
            byte[] bytes = Files.readAllBytes(fichierService.resolve(p.getCheminPdf()));
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(bytes);
            byte[] sig = Base64.getDecoder().decode(p.getSignatureEd25519());
            return crypto.verifyEd25519(digest, sig);
        } catch (Exception e) {
            return false;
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
        Pageable pageable = PageRequest.of(Math.max(page, 0), Math.min(Math.max(size, 1), 50),
                Sort.by(Sort.Direction.DESC, "datePublication", "id"));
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
                        cb.like(cb.lower(root.get("auteurNom")), like)
                ));
            }
            if (type != null && !type.isBlank()) predicates.add(cb.equal(root.get("type"), type.trim().toUpperCase()));
            if (domaine != null && !domaine.isBlank()) predicates.add(cb.equal(cb.lower(cb.coalesce(root.get("domaine"), "")), domaine.trim().toLowerCase()));
            if (specialite != null && !specialite.isBlank()) predicates.add(cb.equal(cb.lower(cb.coalesce(root.get("specialite"), "")), specialite.trim().toLowerCase()));
            if (annee != null) predicates.add(cb.equal(root.get("annee"), annee));
            if (ville != null && !ville.isBlank()) predicates.add(cb.equal(cb.lower(cb.coalesce(root.get("ville"), "")), ville.trim().toLowerCase()));
            if (niveauComplexite != null && !niveauComplexite.isBlank()) predicates.add(cb.equal(root.get("niveauComplexite"), niveauComplexite.trim().toUpperCase()));
            return cb.and(predicates.toArray(new Predicate[0]));
        };
        Page<Projet> result = projetRepository.findAll(spec, pageable);
        return PageResponse.from(result, ProjetResponse::from);
    }

    @Transactional(readOnly = true)
    public ProjetResponse consulterPublie(Long id) {
        Projet p = projetRepository.findById(id).orElseThrow(() -> new ResourceNotFoundException("Projet introuvable"));
        if (!ProjetStatut.PUBLIE.name().equals(p.getStatut())) throw new ResourceNotFoundException("Projet non publié");
        return ProjetResponse.from(p);
    }

    @Transactional(readOnly = true)
    public Path chargerPdfPublie(Long id) {
        Projet p = projetRepository.findById(id).orElseThrow(() -> new ResourceNotFoundException("Projet introuvable"));
        if (!ProjetStatut.PUBLIE.name().equals(p.getStatut()) || p.getCheminPdf() == null) throw new ResourceNotFoundException("PDF indisponible");
        return fichierService.resolve(p.getCheminPdf());
    }

    @Transactional(readOnly = true)
    public PageResponse<ProjetResponse> listerEnAttente(int page, int size) {
        Pageable pageable = PageRequest.of(Math.max(page, 0), Math.min(Math.max(size, 1), 50),
                Sort.by(Sort.Direction.ASC, "dateCreation", "id"));
        Page<Projet> result = projetRepository.findByStatut(ProjetStatut.EN_ATTENTE.name(), pageable);
        return PageResponse.from(result, ProjetResponse::from);
    }

    @Transactional
    public ProjetResponse valider(Long id, String adminEmail) {
        Projet p = projetRepository.findById(id).orElseThrow(() -> new ResourceNotFoundException("Projet introuvable"));
        if (!ProjetStatut.EN_ATTENTE.name().equals(p.getStatut())) throw new ValidationException("Seul un projet EN_ATTENTE peut être validé.");
        p.setStatut(ProjetStatut.PUBLIE.name());
        p.setDatePublication(LocalDateTime.now());
        projetRepository.save(p);
        enregistrerJournal("PROJET", p.getId(), "VALIDE", null, adminEmail);
        return ProjetResponse.from(p);
    }

    @Transactional
    public ProjetResponse refuser(Long id, String motif, String adminEmail) {
        if (motif == null || motif.isBlank()) throw new ValidationException("Le motif de refus est obligatoire.");
        Projet p = projetRepository.findById(id).orElseThrow(() -> new ResourceNotFoundException("Projet introuvable"));
        if (!ProjetStatut.EN_ATTENTE.name().equals(p.getStatut())) throw new ValidationException("Seul un projet EN_ATTENTE peut être refusé.");
        p.setStatut(ProjetStatut.REFUSE.name());
        projetRepository.save(p);
        enregistrerJournal("PROJET", p.getId(), "REFUSE", motif.trim(), adminEmail);
        return ProjetResponse.from(p);
    }

    private void enregistrerJournal(String typeElement, Long idElement, String action, String motif, String adminEmail) {
        AdminUtilisateur admin = adminRepository.findByEmail(adminEmail).orElseThrow(() -> new ValidationException("Administrateur introuvable."));
        JournalValidation j = new JournalValidation();
        j.setTypeElement(typeElement); j.setIdElement(idElement);
        j.setAction(action); j.setMotif(motif); j.setAdminId(admin.getId());
        journalRepository.save(j);
    }
}
