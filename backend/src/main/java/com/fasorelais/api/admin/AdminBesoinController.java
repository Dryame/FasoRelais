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
