#!/usr/bin/env bash
set -euo pipefail

BASE="backend/src/main/java/com/fasorelais/api"
mkdir -p "$BASE"/{besoin/dto,admin}

echo "==> Étape 8 : Module Besoin complet + Structure + validation admin"

# Nettoyage / alignement du dossier PDF créé à la racine lors de l'étape 7
mkdir -p backend/uploads/pdf
if [ -d "./uploads/pdf" ]; then
  cp -n ./uploads/pdf/*.pdf backend/uploads/pdf/ 2>/dev/null || true
  rm -rf ./uploads
fi
grep -q "^uploads/" .gitignore || echo "uploads/" >> .gitignore

# 1. Repository Besoin (recherche + tri)
cat << 'JAVA' > "$BASE/besoin/BesoinRepository.java"
package com.fasorelais.api.besoin;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

public interface BesoinRepository extends JpaRepository<Besoin, Long>, JpaSpecificationExecutor<Besoin> {
    Page<Besoin> findByStatut(String statut, Pageable pageable);
    Page<Besoin> findByStatutAndTitreContainingIgnoreCaseOrStatutAndProblemeContainingIgnoreCase(
            String statut1, String titre, String statut2, String probleme, Pageable pageable);
}
JAVA

# 2. DTOs Besoin
cat << 'JAVA' > "$BASE/besoin/dto/BesoinDepotRequest.java"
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
JAVA

cat << 'JAVA' > "$BASE/besoin/dto/BesoinResponse.java"
package com.fasorelais.api.besoin.dto;

import com.fasorelais.api.besoin.Besoin;
import com.fasorelais.api.structure.Structure;

import java.time.LocalDateTime;

public record BesoinResponse(
        Long id,
        String titre,
        String probleme,
        String lieu,
        String contraintes,
        String statut,
        String codeSuivi,
        String structureNom,
        String structureType,
        String structureVille,
        String structureContact,
        boolean consentementAffichageCoordonnees,
        LocalDateTime dateCreation,
        LocalDateTime dateVerification
) {
    public static BesoinResponse from(Besoin b, boolean forAdmin) {
        Structure s = b.getStructure();
        boolean consent = s != null && s.isConsentementAffichageCoordonnees();
        String contact = (s != null && (forAdmin || consent)) ? s.getContact() : null;
        return new BesoinResponse(
                b.getId(),
                b.getTitre(),
                b.getProbleme(),
                b.getLieu(),
                b.getContraintes(),
                b.getStatut(),
                b.getCodeSuivi(),
                s != null ? s.getNom() : null,
                s != null ? s.getType() : null,
                s != null ? s.getVille() : null,
                contact,
                consent,
                b.getDateCreation(),
                b.getDateVerification()
        );
    }
}
JAVA

# 3. Service Besoin
cat << 'JAVA' > "$BASE/besoin/BesoinService.java"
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
        b.setStructure(s);
        b.setStatut(BesoinStatut.EN_ATTENTE.name());
        b.setCodeSuivi(generateCodeSuivi());
        Besoin saved = besoinRepository.save(b);
        return BesoinResponse.from(saved, false);
    }

    @Transactional(readOnly = true)
    public PageResponse<BesoinResponse> listerOuverts(int page, int size, String q) {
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
                        cb.like(cb.lower(cb.coalesce(root.get("lieu"), "")), like)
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
            StringBuilder sb = new StringBuilder("BES-")
                    .append(Year.now().getValue())
                    .append("-");
            for (int i = 0; i < 6; i++) {
                sb.append(ALPHABET.charAt(random.nextInt(ALPHABET.length())));
            }
            String code = sb.toString();
            boolean exists = besoinRepository.findAll().stream()
                    .anyMatch(x -> code.equals(x.getCodeSuivi()));
            if (!exists) return code;
        }
        throw new ValidationException("Impossible de générer un code de suivi unique.");
    }
}
JAVA

# 4. Controllers Besoin (public + admin)
cat << 'JAVA' > "$BASE/besoin/BesoinController.java"
package com.fasorelais.api.besoin;

import com.fasorelais.api.besoin.dto.BesoinDepotRequest;
import com.fasorelais.api.besoin.dto.BesoinResponse;
import com.fasorelais.api.common.dto.PageResponse;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/besoins")
public class BesoinController {

    private final BesoinService besoinService;

    public BesoinController(BesoinService besoinService) {
        this.besoinService = besoinService;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public BesoinResponse deposer(@Valid @RequestBody BesoinDepotRequest request) {
        return besoinService.deposer(request);
    }

    @GetMapping
    public PageResponse<BesoinResponse> listerOuverts(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) String q) {
        return besoinService.listerOuverts(page, size, q);
    }

    @GetMapping("/{id}")
    public BesoinResponse consulterOuvert(@PathVariable Long id) {
        return besoinService.consulterOuvert(id);
    }
}
JAVA

cat << 'JAVA' > "$BASE/admin/AdminBesoinController.java"
package com.fasorelais.api.admin;

import com.fasorelais.api.admin.dto.DecisionRequest;
import com.fasorelais.api.besoin.BesoinService;
import com.fasorelais.api.besoin.dto.BesoinResponse;
import com.fasorelais.api.common.dto.PageResponse;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/admin/besoins")
public class AdminBesoinController {

    private final BesoinService besoinService;

    public AdminBesoinController(BesoinService besoinService) {
        this.besoinService = besoinService;
    }

    @GetMapping("/en-attente")
    public PageResponse<BesoinResponse> enAttente(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return besoinService.listerEnAttente(page, size);
    }

    @PostMapping("/{id}/valider")
    public BesoinResponse valider(@PathVariable Long id, Authentication authentication) {
        return besoinService.valider(id, authentication.getName());
    }

    @PostMapping("/{id}/refuser")
    public BesoinResponse refuser(@PathVariable Long id,
                                  @RequestBody DecisionRequest request,
                                  Authentication authentication) {
        return besoinService.refuser(id, request.motif(), authentication.getName());
    }
}
JAVA

find "$BASE" -name ".gitkeep" -delete

echo "==> Compilation et packaging..."
(cd backend && mvn -q -DskipTests package)

JAR="backend/target/api-0.0.1-SNAPSHOT.jar"
LOG="backend/target/step8.log"

echo "==> Démarrage temporaire du serveur (PDF_DIR=backend/uploads/pdf)..."
java -jar "$JAR" --app.storage.pdf-dir=backend/uploads/pdf > "$LOG" 2>&1 &
PID=$!
trap 'kill $PID 2>/dev/null || true; wait $PID 2>/dev/null || true' EXIT

for i in $(seq 1 30); do
  if curl -s http://localhost:8080/api/informations/faq >/dev/null 2>&1; then
    break
  fi
  sleep 1
done
curl -fsS http://localhost:8080/api/informations/faq >/dev/null

echo "==> Test 1 : dépôt besoin (structure consentement coordonnées = true)..."
CODE_B1=$(curl -s -o /tmp/besoin1.json -w "%{http_code}" \
  -X POST http://localhost:8080/api/besoins \
  -H "Content-Type: application/json" \
  -d '{
    "titre": "Suivi des stocks de céréales",
    "probleme": "Les coopératives gèrent leurs stocks sur cahier et perdent des données.",
    "lieu": "Koudougou",
    "contraintes": "Connexion instable, électricité limitée, budget réduit",
    "structureNom": "Coopérative Wend-Panga",
    "structureType": "Coopérative",
    "structureVille": "Koudougou",
    "structureContact": "+22670112233 / contact@wendpanga.bf",
    "consentementAffichageCoordonnees": true
  }')
echo "HTTP $CODE_B1"
cat /tmp/besoin1.json
echo ""

B1_ID=$(sed -n 's/.*"id":\([0-9]*\).*/\1/p' /tmp/besoin1.json)
if [ -z "$B1_ID" ]; then
  echo "ERREUR : ID besoin 1 non extrait."
  exit 1
fi

echo "==> Test 2 : besoin non vérifié invisible publiquement (doit être 404)..."
CODE_B1_PUB=$(curl -s -o /tmp/b1_pub_avant.json -w "%{http_code}" "http://localhost:8080/api/besoins/$B1_ID")
echo "HTTP $CODE_B1_PUB"

echo "==> Test 3 : login admin..."
curl -s -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@fasorelais.bf","password":"Admin123!"}' > /tmp/login8.json
TOKEN=$(sed -n 's/.*"token":"\([^"]*\)".*/\1/p' /tmp/login8.json)

echo "==> Test 4 : file d'attente admin des besoins..."
curl -s -H "Authorization: Bearer $TOKEN" \
  "http://localhost:8080/api/admin/besoins/en-attente" > /tmp/attente_b.json
grep -q "\"id\":$B1_ID" /tmp/attente_b.json && echo "OK besoin en attente" || (echo "ECHEC file attente besoin"; exit 1)

echo "==> Test 5 : validation admin du besoin (doit être 200)..."
CODE_B1_VAL=$(curl -s -o /tmp/b1_val.json -w "%{http_code}" \
  -X POST -H "Authorization: Bearer $TOKEN" \
  "http://localhost:8080/api/admin/besoins/$B1_ID/valider")
echo "HTTP $CODE_B1_VAL"

echo "==> Test 6 : consultation publique du besoin vérifié + coordonnées visibles..."
curl -s "http://localhost:8080/api/besoins/$B1_ID" > /tmp/b1_pub.json
cat /tmp/b1_pub.json
echo ""

echo "==> Test 7 : 2e besoin avec consentement=false (coordonnées masquées en public)..."
curl -s -X POST http://localhost:8080/api/besoins \
  -H "Content-Type: application/json" \
  -d '{
    "titre": "Gestion des rendez-vous au centre de santé",
    "probleme": "File d attente manuelle et rendez-vous perdus.",
    "lieu": "Ouagadougou",
    "contraintes": "Pas de budget pour un logiciel payant",
    "structureNom": "CSPS Bogodogo",
    "structureType": "Centre de santé",
    "structureVille": "Ouagadougou",
    "structureContact": "+22675554433",
    "consentementAffichageCoordonnees": false
  }' > /tmp/besoin2.json
B2_ID=$(sed -n 's/.*"id":\([0-9]*\).*/\1/p' /tmp/besoin2.json)

curl -s -X POST -H "Authorization: Bearer $TOKEN" \
  "http://localhost:8080/api/admin/besoins/$B2_ID/valider" > /dev/null

echo "Détail public du besoin 2 (structureContact doit être null) :"
curl -s "http://localhost:8080/api/besoins/$B2_ID"
echo ""

echo "==> Test 8 : 3e besoin refusé avec motif..."
curl -s -X POST http://localhost:8080/api/besoins \
  -H "Content-Type: application/json" \
  -d '{
    "titre": "Besoin incomplet",
    "probleme": "Description trop vague",
    "structureNom": "Association Test",
    "structureType": "Association",
    "consentementAffichageCoordonnees": false
  }' > /tmp/besoin3.json
B3_ID=$(sed -n 's/.*"id":\([0-9]*\).*/\1/p' /tmp/besoin3.json)

CODE_B3_REF=$(curl -s -o /tmp/b3_ref.json -w "%{http_code}" \
  -X POST -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"motif":"Problème insuffisamment décrit pour vérification"}' \
  "http://localhost:8080/api/admin/besoins/$B3_ID/refuser")
echo "Refus besoin 3 HTTP $CODE_B3_REF"

echo "==> Vérification en base :"
PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db \
  -c "SELECT b.id, b.titre, b.statut, b.code_suivi, s.nom AS structure, s.consentement_affichage_coordonnees AS consent FROM besoin b JOIN structure s ON s.id = b.structure_id ORDER BY b.id;"

PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db \
  -c "SELECT type_element, id_element, action, motif, admin_id FROM journal_validation ORDER BY id;"

echo "==> Vérification du dossier PDF backend/uploads/pdf :"
ls -lh backend/uploads/pdf/ || true

kill $PID 2>/dev/null || true
wait $PID 2>/dev/null || true

echo ""
echo "==> Étape 8 terminée avec succès."
