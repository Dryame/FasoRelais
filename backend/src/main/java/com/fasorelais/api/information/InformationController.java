package com.fasorelais.api.information;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/informations")
public class InformationController {

    @GetMapping("/faq")
    public List<Map<String, String>> faq() {
        return List.of(
                Map.of("q", "Comment déposer un projet ?", "r", "Remplissez le formulaire de dépôt avec un PDF."),
                Map.of("q", "Pourquoi mon projet est-il en attente ?", "r", "Un administrateur doit le vérifier avant publication.")
        );
    }
}
