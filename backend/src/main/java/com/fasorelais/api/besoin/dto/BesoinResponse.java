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
