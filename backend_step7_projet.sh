#!/usr/bin/env bash
set -euo pipefail

BASE="backend/src/main/java/com/fasorelais/api"
mkdir -p "$BASE"/{common/dto,fichier,projet/dto,admin/dto,admin}

echo "==> Étape 7 : Module Projet + stockage PDF + validation admin + journal"

# 1. DTO de pagination
cat << 'JAVA' > "$BASE/common/dto/PageResponse.java"
package com.fasorelais.api.common.dto;

import org.springframework.data.domain.Page;
import java.util.List;
import java.util.function.Function;

public record PageResponse<T>(
        List<T> content,
        int page,
        int size,
        long totalElements,
        int totalPages
) {
    public static <E, T> PageResponse<T> from(Page<E> page, Function<E, T> mapper) {
        return new PageResponse<>(
                page.getContent().stream().map(mapper).toList(),
                page.getNumber(),
                page.getSize(),
                page.getTotalElements(),
                page.getTotalPages()
        );
    }
}
JAVA

# 2. Mise à jour GlobalExceptionHandler (ajout fichier trop volumineux)
cat << 'JAVA' > "$BASE/common/exception/GlobalExceptionHandler.java"
package com.fasorelais.api.common.exception;

import com.fasorelais.api.common.dto.ApiError;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.core.AuthenticationException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.multipart.MaxUploadSizeExceededException;

import java.time.Instant;
import java.util.HashMap;
import java.util.Map;

@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<ApiError> handleNotFound(ResourceNotFoundException ex) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND)
                .body(new ApiError("NOT_FOUND", ex.getMessage(), Map.of(), Instant.now()));
    }

    @ExceptionHandler(ValidationException.class)
    public ResponseEntity<ApiError> handleValidation(ValidationException ex) {
        return ResponseEntity.badRequest()
                .body(new ApiError("VALIDATION_ERROR", ex.getMessage(), Map.of(), Instant.now()));
    }

    @ExceptionHandler(FileStorageException.class)
    public ResponseEntity<ApiError> handleFile(FileStorageException ex) {
        return ResponseEntity.badRequest()
                .body(new ApiError("FILE_ERROR", ex.getMessage(), Map.of(), Instant.now()));
    }

    @ExceptionHandler(MaxUploadSizeExceededException.class)
    public ResponseEntity<ApiError> handleMaxUpload(MaxUploadSizeExceededException ex) {
        return ResponseEntity.badRequest()
                .body(new ApiError("FILE_TOO_LARGE", "Le fichier dépasse la taille maximale autorisée (10 Mo)", Map.of(), Instant.now()));
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ApiError> handleMethodArgumentNotValid(MethodArgumentNotValidException ex) {
        Map<String, String> details = new HashMap<>();
        ex.getBindingResult().getFieldErrors()
                .forEach(err -> details.put(err.getField(), err.getDefaultMessage()));
        return ResponseEntity.badRequest()
                .body(new ApiError("VALIDATION_ERROR", "Champs invalides", details, Instant.now()));
    }

    @ExceptionHandler({BadCredentialsException.class, AuthenticationException.class})
    public ResponseEntity<ApiError> handleAuth(AuthenticationException ex) {
        return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                .body(new ApiError("UNAUTHORIZED", "Identifiants invalides", Map.of(), Instant.now()));
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ApiError> handleGeneric(Exception ex) {
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                .body(new ApiError("INTERNAL_ERROR", "Erreur interne du serveur", Map.of(), Instant.now()));
    }
}
JAVA

# 3. Module Fichier (validation PDF + stockage)
cat << 'JAVA' > "$BASE/fichier/PdfValidator.java"
package com.fasorelais.api.fichier;

import com.fasorelais.api.common.exception.FileStorageException;
import org.springframework.stereotype.Component;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;

@Component
public class PdfValidator {

    private static final long MAX_SIZE_BYTES = 10L * 1024 * 1024; // 10 Mo

    public void validate(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new FileStorageException("Le fichier PDF est obligatoire.");
        }
        if (file.getSize() > MAX_SIZE_BYTES) {
            throw new FileStorageException("Le fichier dépasse la taille maximale autorisée (10 Mo).");
        }
        String name = file.getOriginalFilename();
        if (name == null || !name.toLowerCase().endsWith(".pdf")) {
            throw new FileStorageException("Seuls les fichiers .pdf sont acceptés.");
        }
        String contentType = file.getContentType();
        if (contentType != null && !contentType.equalsIgnoreCase("application/pdf")
                && !contentType.equalsIgnoreCase("application/octet-stream")) {
            throw new FileStorageException("Type MIME invalide : application/pdf attendu.");
        }
        try (InputStream in = file.getInputStream()) {
            byte[] header = in.readNBytes(5);
            String magic = new String(header);
            if (!"%PDF-".equals(magic)) {
                throw new FileStorageException("Le contenu du fichier n'est pas un PDF valide.");
            }
        } catch (IOException e) {
            throw new FileStorageException("Impossible de lire le fichier envoyé.", e);
        }
    }
}
JAVA

cat << 'JAVA' > "$BASE/fichier/FichierService.java"
package com.fasorelais.api.fichier;

import com.fasorelais.api.common.exception.FileStorageException;
import com.fasorelais.api.config.StorageProperties;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.*;
import java.util.UUID;

@Service
public class FichierService {

    private final StorageProperties storageProperties;
    private final PdfValidator pdfValidator;

    public FichierService(StorageProperties storageProperties, PdfValidator pdfValidator) {
        this.storageProperties = storageProperties;
        this.pdfValidator = pdfValidator;
    }

    public StoredPdf storePdf(MultipartFile file) {
        pdfValidator.validate(file);
        try {
            Path root = rootDir();
            Files.createDirectories(root);
            String filename = UUID.randomUUID() + ".pdf";
            Path target = root.resolve(filename).normalize();
            if (!target.startsWith(root)) {
                throw new FileStorageException("Chemin de stockage invalide.");
            }
            try (InputStream in = file.getInputStream()) {
                Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
            }
            return new StoredPdf(filename, file.getSize());
        } catch (IOException e) {
            throw new FileStorageException("Erreur lors de l'enregistrement du PDF.", e);
        }
    }

    public Path resolve(String filename) {
        Path root = rootDir();
        Path target = root.resolve(filename).normalize();
        if (!target.startsWith(root)) {
            throw new FileStorageException("Accès fichier invalide.");
        }
        if (!Files.exists(target)) {
            throw new FileStorageException("Fichier PDF introuvable.");
        }
        return target;
    }

    public void deleteQuietly(String filename) {
        if (filename == null) return;
        try {
            Path root = rootDir();
            Path target = root.resolve(filename).normalize();
            if (target.startsWith(root)) {
                Files.deleteIfExists(target);
            }
        } catch (IOException ignored) {
        }
    }

    private Path rootDir() {
        return Paths.get(storageProperties.getPdfDir()).toAbsolutePath().normalize();
    }

    public record StoredPdf(String filename, long size) {}
}
JAVA

# 4. Repository Projet avec JpaSpecificationExecutor
cat << 'JAVA' > "$BASE/projet/ProjetRepository.java"
package com.fasorelais.api.projet;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

public interface ProjetRepository extends JpaRepository<Projet, Long>, JpaSpecificationExecutor<Projet> {
    Page<Projet> findByStatut(String statut, Pageable pageable);
}
JAVA

# 5. DTO Projet
cat << 'JAVA' > "$BASE/projet/dto/ProjetDepotRequest.java"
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

    @Size(max = 100)
    private String ville;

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
    public String getVille() { return ville; }
    public void setVille(String ville) { this.ville = ville; }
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
JAVA

cat << 'JAVA' > "$BASE/projet/dto/ProjetResponse.java"
package com.fasorelais.api.projet.dto;

import com.fasorelais.api.projet.Projet;

import java.time.LocalDateTime;

public record ProjetResponse(
        Long id,
        String titre,
        String type,
        String resume,
        Integer annee,
        String domaine,
        String ville,
        Long taillePdf,
        boolean pdfDisponible,
        String pdfUrl,
        String statut,
        String auteurNom,
        String encadrant,
        String contactEmail,
        String contactTelephone,
        LocalDateTime dateCreation,
        LocalDateTime datePublication
) {
    public static ProjetResponse from(Projet p) {
        boolean consent = p.isConsentementContact();
        return new ProjetResponse(
                p.getId(),
                p.getTitre(),
                p.getType(),
                p.getResume(),
                p.getAnnee(),
                p.getDomaine(),
                p.getVille(),
                p.getTaillePdf(),
                p.getCheminPdf() != null && !p.getCheminPdf().isBlank(),
                p.getCheminPdf() != null && !p.getCheminPdf().isBlank()
                        ? "/api/projets/" + p.getId() + "/pdf"
                        : null,
                p.getStatut(),
                p.getAuteurNom(),
                p.getEncadrant(),
                consent ? p.getAuteurEmail() : null,
                consent ? p.getAuteurTelephone() : null,
                p.getDateCreation(),
                p.getDatePublication()
        );
    }
}
JAVA

cat << 'JAVA' > "$BASE/admin/dto/DecisionRequest.java"
package com.fasorelais.api.admin.dto;

public record DecisionRequest(String motif) {}
JAVA

# 6. Service Projet
cat << 'JAVA' > "$BASE/projet/ProjetService.java"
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
import jakarta.persistence.criteria.Predicate;
import org.springframework.data.domain.*;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.nio.file.Path;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Service
public class ProjetService {

    private final ProjetRepository projetRepository;
    private final FichierService fichierService;
    private final JournalValidationRepository journalRepository;
    private final AdminUtilisateurRepository adminRepository;

    public ProjetService(ProjetRepository projetRepository,
                         FichierService fichierService,
                         JournalValidationRepository journalRepository,
                         AdminUtilisateurRepository adminRepository) {
        this.projetRepository = projetRepository;
        this.fichierService = fichierService;
        this.journalRepository = journalRepository;
        this.adminRepository = adminRepository;
    }

    @Transactional
    public ProjetResponse deposer(ProjetDepotRequest request, MultipartFile pdf) {
        FichierService.StoredPdf stored = fichierService.storePdf(pdf);
        try {
            Projet p = new Projet();
            p.setTitre(request.getTitre().trim());
            p.setType(request.getType());
            p.setResume(request.getResume());
            p.setAnnee(request.getAnnee());
            p.setDomaine(request.getDomaine());
            p.setVille(request.getVille());
            p.setAuteurNom(request.getAuteurNom().trim());
            p.setAuteurEmail(request.getAuteurEmail());
            p.setAuteurTelephone(request.getAuteurTelephone());
            p.setEncadrant(request.getEncadrant());
            p.setConsentementContact(request.isConsentementContact());
            p.setCheminPdf(stored.filename());
            p.setTaillePdf(stored.size());
            p.setStatut(ProjetStatut.EN_ATTENTE.name());
            Projet saved = projetRepository.save(p);
            return ProjetResponse.from(saved);
        } catch (RuntimeException e) {
            fichierService.deleteQuietly(stored.filename());
            throw e;
        }
    }

    @Transactional(readOnly = true)
    public PageResponse<ProjetResponse> listerPublies(int page, int size, String q, String type,
                                                      String domaine, Integer annee, String ville) {
        Pageable pageable = PageRequest.of(
                Math.max(page, 0),
                Math.min(Math.max(size, 1), 50),
                Sort.by(Sort.Direction.DESC, "datePublication", "id")
        );

        Specification<Projet> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            predicates.add(cb.equal(root.get("statut"), ProjetStatut.PUBLIE.name()));

            if (q != null && !q.isBlank()) {
                String like = "%" + q.trim().toLowerCase() + "%";
                predicates.add(cb.or(
                        cb.like(cb.lower(root.get("titre")), like),
                        cb.like(cb.lower(cb.coalesce(root.get("resume"), "")), like),
                        cb.like(cb.lower(cb.coalesce(root.get("domaine"), "")), like)
                ));
            }
            if (type != null && !type.isBlank()) {
                predicates.add(cb.equal(root.get("type"), type.trim().toUpperCase()));
            }
            if (domaine != null && !domaine.isBlank()) {
                predicates.add(cb.equal(cb.lower(cb.coalesce(root.get("domaine"), "")), domaine.trim().toLowerCase()));
            }
            if (annee != null) {
                predicates.add(cb.equal(root.get("annee"), annee));
            }
            if (ville != null && !ville.isBlank()) {
                predicates.add(cb.equal(cb.lower(cb.coalesce(root.get("ville"), "")), ville.trim().toLowerCase()));
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };

        Page<Projet> result = projetRepository.findAll(spec, pageable);
        return PageResponse.from(result, ProjetResponse::from);
    }

    @Transactional(readOnly = true)
    public ProjetResponse consulterPublie(Long id) {
        Projet p = projetRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Projet introuvable"));
        if (!ProjetStatut.PUBLIE.name().equals(p.getStatut())) {
            throw new ResourceNotFoundException("Projet non publié");
        }
        return ProjetResponse.from(p);
    }

    @Transactional(readOnly = true)
    public Path chargerPdfPublie(Long id) {
        Projet p = projetRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Projet introuvable"));
        if (!ProjetStatut.PUBLIE.name().equals(p.getStatut()) || p.getCheminPdf() == null) {
            throw new ResourceNotFoundException("PDF indisponible");
        }
        return fichierService.resolve(p.getCheminPdf());
    }

    @Transactional(readOnly = true)
    public PageResponse<ProjetResponse> listerEnAttente(int page, int size) {
        Pageable pageable = PageRequest.of(
                Math.max(page, 0),
                Math.min(Math.max(size, 1), 50),
                Sort.by(Sort.Direction.ASC, "dateCreation", "id")
        );
        Page<Projet> result = projetRepository.findByStatut(ProjetStatut.EN_ATTENTE.name(), pageable);
        return PageResponse.from(result, ProjetResponse::from);
    }

    @Transactional
    public ProjetResponse valider(Long id, String adminEmail) {
        Projet p = projetRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Projet introuvable"));
        if (!ProjetStatut.EN_ATTENTE.name().equals(p.getStatut())) {
            throw new ValidationException("Seul un projet EN_ATTENTE peut être validé.");
        }
        p.setStatut(ProjetStatut.PUBLIE.name());
        p.setDatePublication(LocalDateTime.now());
        projetRepository.save(p);
        enregistrerJournal("PROJET", p.getId(), "VALIDE", null, adminEmail);
        return ProjetResponse.from(p);
    }

    @Transactional
    public ProjetResponse refuser(Long id, String motif, String adminEmail) {
        if (motif == null || motif.isBlank()) {
            throw new ValidationException("Le motif de refus est obligatoire.");
        }
        Projet p = projetRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Projet introuvable"));
        if (!ProjetStatut.EN_ATTENTE.name().equals(p.getStatut())) {
            throw new ValidationException("Seul un projet EN_ATTENTE peut être refusé.");
        }
        p.setStatut(ProjetStatut.REFUSE.name());
        projetRepository.save(p);
        enregistrerJournal("PROJET", p.getId(), "REFUSE", motif.trim(), adminEmail);
        return ProjetResponse.from(p);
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
}
JAVA

# 7. Controllers Projet + Admin Projet
cat << 'JAVA' > "$BASE/projet/ProjetController.java"
package com.fasorelais.api.projet;

import com.fasorelais.api.common.dto.PageResponse;
import com.fasorelais.api.projet.dto.ProjetDepotRequest;
import com.fasorelais.api.projet.dto.ProjetResponse;
import jakarta.validation.Valid;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.nio.file.Path;

@RestController
@RequestMapping("/api/projets")
public class ProjetController {

    private final ProjetService projetService;

    public ProjetController(ProjetService projetService) {
        this.projetService = projetService;
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public ProjetResponse deposer(@Valid @ModelAttribute ProjetDepotRequest request,
                                  @RequestPart("pdf") MultipartFile pdf) {
        return projetService.deposer(request, pdf);
    }

    @GetMapping
    public PageResponse<ProjetResponse> lister(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) String q,
            @RequestParam(required = false) String type,
            @RequestParam(required = false) String domaine,
            @RequestParam(required = false) Integer annee,
            @RequestParam(required = false) String ville) {
        return projetService.listerPublies(page, size, q, type, domaine, annee, ville);
    }

    @GetMapping("/{id}")
    public ProjetResponse consulter(@PathVariable Long id) {
        return projetService.consulterPublie(id);
    }

    @GetMapping("/{id}/pdf")
    public ResponseEntity<Resource> telechargerPdf(@PathVariable Long id) {
        Path path = projetService.chargerPdfPublie(id);
        Resource resource = new FileSystemResource(path);
        return ResponseEntity.ok()
                .contentType(MediaType.APPLICATION_PDF)
                .header(HttpHeaders.CONTENT_DISPOSITION,
                        "inline; filename=\"projet-" + id + ".pdf\"")
                .body(resource);
    }
}
JAVA

cat << 'JAVA' > "$BASE/admin/AdminProjetController.java"
package com.fasorelais.api.admin;

import com.fasorelais.api.admin.dto.DecisionRequest;
import com.fasorelais.api.common.dto.PageResponse;
import com.fasorelais.api.projet.ProjetService;
import com.fasorelais.api.projet.dto.ProjetResponse;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/admin/projets")
public class AdminProjetController {

    private final ProjetService projetService;

    public AdminProjetController(ProjetService projetService) {
        this.projetService = projetService;
    }

    @GetMapping("/en-attente")
    public PageResponse<ProjetResponse> enAttente(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return projetService.listerEnAttente(page, size);
    }

    @PostMapping("/{id}/valider")
    public ProjetResponse valider(@PathVariable Long id, Authentication authentication) {
        return projetService.valider(id, authentication.getName());
    }

    @PostMapping("/{id}/refuser")
    public ProjetResponse refuser(@PathVariable Long id,
                                  @RequestBody DecisionRequest request,
                                  Authentication authentication) {
        return projetService.refuser(id, request.motif(), authentication.getName());
    }
}
JAVA

find "$BASE" -name ".gitkeep" -delete

echo "==> Compilation et packaging..."
(cd backend && mvn -q -DskipTests package)

JAR="backend/target/api-0.0.1-SNAPSHOT.jar"
LOG="backend/target/step7.log"

echo "==> Démarrage temporaire du serveur pour les tests..."
java -jar "$JAR" > "$LOG" 2>&1 &
PID=$!
trap 'kill $PID 2>/dev/null || true; wait $PID 2>/dev/null || true' EXIT

for i in $(seq 1 30); do
  if curl -s http://localhost:8080/api/informations/faq >/dev/null 2>&1; then
    break
  fi
  sleep 1
done
curl -fsS http://localhost:8080/api/informations/faq >/dev/null

# Faux PDF (texte)
echo "Ceci n'est pas un PDF" > /tmp/faux.pdf
# Vrai mini PDF
cat << 'PDF' > /tmp/valide.pdf
%PDF-1.4
1 0 obj
<< /Type /Catalog >>
endobj
trailer
<< /Root 1 0 R >>
%%EOF
PDF

echo "==> Test 1 : dépôt avec faux PDF (doit être 400)..."
CODE_FAUX=$(curl -s -o /tmp/res_faux.json -w "%{http_code}" \
  -X POST http://localhost:8080/api/projets \
  -F "titre=Faux PDF" \
  -F "type=PFE" \
  -F "auteurNom=Test Etudiant" \
  -F "consentementContact=true" \
  -F "pdf=@/tmp/faux.pdf;type=application/pdf")
echo "HTTP $CODE_FAUX"

echo "==> Test 2 : dépôt valide (doit être 201)..."
CODE_DEPOT=$(curl -s -o /tmp/res_depot.json -w "%{http_code}" \
  -X POST http://localhost:8080/api/projets \
  -F "titre=Plateforme de suivi des coopératives" \
  -F "type=PFE" \
  -F "resume=Prototype de gestion des stocks pour coopératives agricoles" \
  -F "annee=2026" \
  -F "domaine=Agriculture" \
  -F "ville=Ouagadougou" \
  -F "auteurNom=Idrissa Yameogo" \
  -F "auteurEmail=idrissa@example.bf" \
  -F "auteurTelephone=+22670000000" \
  -F "encadrant=Dr Traore" \
  -F "consentementContact=true" \
  -F "pdf=@/tmp/valide.pdf;type=application/pdf")
echo "HTTP $CODE_DEPOT"
cat /tmp/res_depot.json
echo ""

PROJ_ID=$(sed -n 's/.*"id":\([0-9]*\).*/\1/p' /tmp/res_depot.json)
if [ -z "$PROJ_ID" ]; then
  echo "ERREUR : ID projet non extrait."
  exit 1
fi

echo "==> Test 3 : projet non publié invisible publiquement (doit être 404)..."
CODE_NON_PUBLIE=$(curl -s -o /tmp/res_non_publie.json -w "%{http_code}" "http://localhost:8080/api/projets/$PROJ_ID")
echo "HTTP $CODE_NON_PUBLIE"

echo "==> Test 4 : login admin..."
curl -s -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@fasorelais.bf","password":"Admin123!"}' > /tmp/login7.json
TOKEN=$(sed -n 's/.*"token":"\([^"]*\)".*/\1/p' /tmp/login7.json)

echo "==> Test 5 : file d'attente admin contient le projet..."
curl -s -H "Authorization: Bearer $TOKEN" \
  "http://localhost:8080/api/admin/projets/en-attente" > /tmp/attente.json
grep -q "\"id\":$PROJ_ID" /tmp/attente.json && echo "OK projet en attente" || (echo "ECHEC file attente"; exit 1)

echo "==> Test 6 : validation admin (doit être 200)..."
CODE_VALID=$(curl -s -o /tmp/res_valid.json -w "%{http_code}" \
  -X POST -H "Authorization: Bearer $TOKEN" \
  "http://localhost:8080/api/admin/projets/$PROJ_ID/valider")
echo "HTTP $CODE_VALID"

echo "==> Test 7 : consultation publique + téléchargement PDF..."
CODE_PUB=$(curl -s -o /tmp/res_pub.json -w "%{http_code}" "http://localhost:8080/api/projets/$PROJ_ID")
echo "Détail public HTTP $CODE_PUB"

CODE_PDF=$(curl -s -o /tmp/res_pdf.pdf -w "%{http_code}" "http://localhost:8080/api/projets/$PROJ_ID/pdf")
echo "PDF HTTP $CODE_PDF"
head -c 5 /tmp/res_pdf.pdf && echo " <- entête PDF"

echo "==> Test 8 : dépôt d'un 2e projet puis refus motivé..."
curl -s -X POST http://localhost:8080/api/projets \
  -F "titre=Projet à refuser" \
  -F "type=PFA" \
  -F "auteurNom=Etudiant Test" \
  -F "consentementContact=true" \
  -F "pdf=@/tmp/valide.pdf;type=application/pdf" > /tmp/res_depot2.json
PROJ_ID2=$(sed -n 's/.*"id":\([0-9]*\).*/\1/p' /tmp/res_depot2.json)

CODE_REFUS=$(curl -s -o /tmp/res_refus.json -w "%{http_code}" \
  -X POST -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"motif":"Document incomplet"}' \
  "http://localhost:8080/api/admin/projets/$PROJ_ID2/refuser")
echo "Refus HTTP $CODE_REFUS"
cat /tmp/res_refus.json
echo ""

echo "==> Vérification en base (projets + journal) :"
PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db \
  -c "SELECT id, titre, statut, taille_pdf, LEFT(chemin_pdf, 12) AS pdf_prefix FROM projet ORDER BY id;"
PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db \
  -c "SELECT type_element, id_element, action, motif, admin_id FROM journal_validation ORDER BY id;"

echo "==> Vérification du fichier PDF stocké sur disque :"
ls -lh backend/uploads/pdf/ || true

kill $PID 2>/dev/null || true
wait $PID 2>/dev/null || true

echo ""
echo "==> Étape 7 terminée avec succès."
