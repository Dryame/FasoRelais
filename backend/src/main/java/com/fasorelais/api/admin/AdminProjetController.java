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
