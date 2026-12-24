package com.fasorelais.api.besoin.dto;

import com.fasorelais.api.besoin.Besoin;
import com.fasorelais.api.security.AsymmetricCryptoService;
import com.fasorelais.api.structure.Structure;
import java.time.LocalDateTime;

public record BesoinResponse(
        Long id, String titre, String probleme, String lieu, String contraintes,
        String axeSouverainete, String statut, String codeSuivi,
        String structureNom, String structureType, String structureVille,
        String structureContact, boolean consentementAffichageCoordonnees,
        LocalDateTime dateCreation, LocalDateTime dateVerification
) {
    public static BesoinResponse from(Besoin b, boolean forAdmin, AsymmetricCryptoService crypto) {
        Structure s = b.getStructure();
        boolean consent = s != null && s.isConsentementAffichageCoordonnees();
        String contact = null;
        if (s != null && (forAdmin || consent)) {
            contact = s.getContactChiffre() != null
                    ? crypto.decryptX25519(s.getContactChiffre())
                    : s.getContact();
        }
        return new BesoinResponse(
                b.getId(), b.getTitre(), b.getProbleme(), b.getLieu(), b.getContraintes(),
                b.getAxeSouverainete(), b.getStatut(), b.getCodeSuivi(),
                s != null ? s.getNom() : null, s != null ? s.getType() : null,
                s != null ? s.getVille() : null, contact, consent,
                b.getDateCreation(), b.getDateVerification()
        );
    }
}
