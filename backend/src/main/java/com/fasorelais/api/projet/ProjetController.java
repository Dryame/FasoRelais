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
import java.util.Map;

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
            @RequestParam(required = false) String ville,
            @RequestParam(required = false) String niveauComplexite,
            @RequestParam(required = false) String specialite) {
        return projetService.listerPublies(page, size, q, type, domaine, annee, ville, niveauComplexite, specialite);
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
                .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=\"projet-" + id + ".pdf\"")
                .body(resource);
    }

    @GetMapping("/{id}/verify-signature")
    public Map<String, Object> verifierSignature(@PathVariable Long id) {
        boolean valide = projetService.verifierSignaturePdf(id);
        return Map.of("projetId", id, "signatureEd25519Valide", valide, "algorithme", "Ed25519");
    }
}
