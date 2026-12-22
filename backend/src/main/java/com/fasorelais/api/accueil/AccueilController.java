package com.fasorelais.api.accueil;

import com.fasorelais.api.accueil.dto.AccueilResponse;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/accueil")
public class AccueilController {

    private final AccueilService accueilService;

    public AccueilController(AccueilService accueilService) {
        this.accueilService = accueilService;
    }

    @GetMapping
    public AccueilResponse accueil() {
        return accueilService.charger();
    }
}
