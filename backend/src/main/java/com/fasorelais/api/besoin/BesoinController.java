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
            @RequestParam(defaultValue = "12") int size,
            @RequestParam(required = false) String q,
            @RequestParam(required = false) String axe) {
        return besoinService.listerOuverts(page, size, q, axe);
    }

    @GetMapping("/{id}")
    public BesoinResponse consulterOuvert(@PathVariable Long id) {
        return besoinService.consulterOuvert(id);
    }
}
