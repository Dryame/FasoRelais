package com.fasorelais.api.besoin;

import com.fasorelais.api.admin.AdminUtilisateur;
import com.fasorelais.api.admin.AdminUtilisateurRepository;
import com.fasorelais.api.admin.JournalValidation;
import com.fasorelais.api.admin.JournalValidationRepository;
import com.fasorelais.api.besoin.dto.BesoinDepotRequest;
import com.fasorelais.api.besoin.dto.BesoinResponse;
import com.fasorelais.api.common.dto.PageResponse;
import com.fasorelais.api.common.exception.ResourceNotFoundException;
import com.fasorelais.api.common.exception.ValidationException;
import com.fasorelais.api.structure.Structure;
import com.fasorelais.api.structure.StructureRepository;
import jakarta.persistence.criteria.Predicate;
import org.springframework.data.domain.*;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.time.Year;
import java.util.ArrayList;
import java.util.List;

@Service
public class BesoinService {

    private static final String ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private final SecureRandom random = new SecureRandom();

    private final BesoinRepository besoinRepository;
    private final StructureRepository structureRepository;
    private final JournalValidationRepository journalRepository;
    private final AdminUtilisateurRepository adminRepository;

    public BesoinService(BesoinRepository besoinRepository,
                         StructureRepository structureRepository,
                         JournalValidationRepository journalRepository,
                         AdminUtilisateurRepository adminRepository) {
        this.besoinRepository = besoinRepository;
        this.structureRepository = structureRepository;
        this.journalRepository = journalRepository;
        this.adminRepository = adminRepository;
    }

    @Transactional
    public BesoinResponse deposer(BesoinDepotRequest req) {
        Structure s = new Structure();
        s.setNom(req.getStructureNom().trim());
        s.setType(req.getStructureType().trim());
        s.setVille(req.getStructureVille());
        s.setContact(req.getStructureContact());
        s.setConsentementAffichageCoordonnees(req.isConsentementAffichageCoordonnees());
        s = structureRepository.save(s);

        Besoin b = new Besoin();
        b.setTitre(req.getTitre().trim());
        b.setProbleme(req.getProbleme().trim());
        b.setLieu(req.getLieu());
        b.setContraintes(req.getContraintes());
        b.setAxeSouverainete(
                req.getAxeSouverainete() != null && !req.getAxeSouverainete().isBlank()
                        ? req.getAxeSouverainete().trim()
                        : "Données & Gouvernance locale"
        );
        b.setStructure(s);
        b.setStatut(BesoinStatut.EN_ATTENTE.name());
        b.setCodeSuivi(generateCodeSuivi());
        Besoin saved = besoinRepository.save(b);
        return BesoinResponse.from(saved, false);
    }

    @Transactional(readOnly = true)
    public PageResponse<BesoinResponse> listerOuverts(int page, int size, String q, String axe) {
        Pageable pageable = PageRequest.of(
                Math.max(page, 0),
                Math.min(Math.max(size, 1), 50),
                Sort.by(Sort.Direction.DESC, "dateVerification", "id")
        );
        Specification<Besoin> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            predicates.add(cb.equal(root.get("statut"), BesoinStatut.VERIFIE_OUVERT.name()));

            if (q != null && !q.isBlank()) {
                String like = "%" + q.trim().toLowerCase() + "%";
                predicates.add(cb.or(
                        cb.like(cb.lower(root.get("titre")), like),
                        cb.like(cb.lower(root.get("probleme")), like),
                        cb.like(cb.lower(cb.coalesce(root.get("lieu"), "")), like),
                        cb.like(cb.lower(cb.coalesce(root.get("axeSouverainete"), "")), like),
                        cb.like(cb.lower(cb.coalesce(root.get("contraintes"), "")), like)
                ));
            }
            if (axe != null && !axe.isBlank()) {
                predicates.add(cb.equal(
                        cb.lower(cb.coalesce(root.get("axeSouverainete"), "")),
                        axe.trim().toLowerCase()
                ));
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };
        Page<Besoin> result = besoinRepository.findAll(spec, pageable);
        return PageResponse.from(result, b -> BesoinResponse.from(b, false));
    }

    @Transactional(readOnly = true)
    public BesoinResponse consulterOuvert(Long id) {
        Besoin b = besoinRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Besoin introuvable"));
        if (!BesoinStatut.VERIFIE_OUVERT.name().equals(b.getStatut())) {
            throw new ResourceNotFoundException("Besoin non publié");
        }
        return BesoinResponse.from(b, false);
    }

    @Transactional(readOnly = true)
    public PageResponse<BesoinResponse> listerEnAttente(int page, int size) {
        Pageable pageable = PageRequest.of(
                Math.max(page, 0),
                Math.min(Math.max(size, 1), 50),
                Sort.by(Sort.Direction.ASC, "dateCreation", "id")
        );
        Page<Besoin> result = besoinRepository.findByStatut(BesoinStatut.EN_ATTENTE.name(), pageable);
        return PageResponse.from(result, b -> BesoinResponse.from(b, true));
    }

    @Transactional
    public BesoinResponse valider(Long id, String adminEmail) {
        Besoin b = besoinRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Besoin introuvable"));
        if (!BesoinStatut.EN_ATTENTE.name().equals(b.getStatut())) {
            throw new ValidationException("Seul un besoin EN_ATTENTE peut être vérifié/validé.");
        }
        b.setStatut(BesoinStatut.VERIFIE_OUVERT.name());
        b.setDateVerification(LocalDateTime.now());
        besoinRepository.save(b);
        enregistrerJournal("BESOIN", b.getId(), "VALIDE", null, adminEmail);
        return BesoinResponse.from(b, true);
    }

    @Transactional
    public BesoinResponse refuser(Long id, String motif, String adminEmail) {
        if (motif == null || motif.isBlank()) {
            throw new ValidationException("Le motif de refus est obligatoire.");
        }
        Besoin b = besoinRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Besoin introuvable"));
        if (!BesoinStatut.EN_ATTENTE.name().equals(b.getStatut())) {
            throw new ValidationException("Seul un besoin EN_ATTENTE peut être refusé.");
        }
        b.setStatut(BesoinStatut.REFUSE.name());
        besoinRepository.save(b);
        enregistrerJournal("BESOIN", b.getId(), "REFUSE", motif.trim(), adminEmail);
        return BesoinResponse.from(b, true);
    }

    private void enregistrerJournal(String typeElement, Long idElement, String action, String motif, String adminEmail) {
        AdminUtilisateur admin = adminRepository.findByEmail(adminEmail)
                .orElseThrow(() -> new ValidationException("Administrateur introuvable."));
        JournalValidation j = new JournalValidation();
        j.setTypeElement(typeElement);
        j.setIdElement(idElement);
        j.setAction(action);
        j.setMotif(motif);
        j.setAdminId(admin.getId());
        journalRepository.save(j);
    }

    private String generateCodeSuivi() {
        for (int attempt = 0; attempt < 10; attempt++) {
            StringBuilder sb = new StringBuilder("BES-").append(Year.now().getValue()).append("-");
            for (int i = 0; i < 6; i++) {
                sb.append(ALPHABET.charAt(random.nextInt(ALPHABET.length())));
            }
            String code = sb.toString();
            if (besoinRepository.findAll().stream().noneMatch(x -> code.equals(x.getCodeSuivi()))) {
                return code;
            }
        }
        throw new ValidationException("Impossible de générer un code de suivi unique.");
    }
}
