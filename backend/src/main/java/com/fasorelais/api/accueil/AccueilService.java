package com.fasorelais.api.accueil;

import com.fasorelais.api.accueil.dto.AccueilResponse;
import com.fasorelais.api.besoin.BesoinRepository;
import com.fasorelais.api.besoin.BesoinStatut;
import com.fasorelais.api.besoin.dto.BesoinResponse;
import com.fasorelais.api.projet.ProjetRepository;
import com.fasorelais.api.projet.ProjetStatut;
import com.fasorelais.api.projet.dto.ProjetResponse;
import com.fasorelais.api.security.AsymmetricCryptoService;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class AccueilService {

    private final ProjetRepository projetRepository;
    private final BesoinRepository besoinRepository;
    private final AsymmetricCryptoService crypto;

    public AccueilService(ProjetRepository projetRepository,
                          BesoinRepository besoinRepository,
                          AsymmetricCryptoService crypto) {
        this.projetRepository = projetRepository;
        this.besoinRepository = besoinRepository;
        this.crypto = crypto;
    }

    @Transactional(readOnly = true)
    public AccueilResponse charger() {
        long projetsPublies = projetRepository.countByStatut(ProjetStatut.PUBLIE.name());
        long besoinsOuverts = besoinRepository.countByStatut(BesoinStatut.VERIFIE_OUVERT.name());

        var derniersProjets = projetRepository
                .findByStatut(
                        ProjetStatut.PUBLIE.name(),
                        PageRequest.of(0, 5, Sort.by(Sort.Direction.DESC, "datePublication", "id"))
                )
                .getContent()
                .stream()
                .map(ProjetResponse::from)
                .toList();

        var besoinsRecents = besoinRepository
                .findByStatut(
                        BesoinStatut.VERIFIE_OUVERT.name(),
                        PageRequest.of(0, 5, Sort.by(Sort.Direction.DESC, "dateVerification", "id"))
                )
                .getContent()
                .stream()
                .map(b -> BesoinResponse.from(b, false, crypto))
                .toList();

        return new AccueilResponse(projetsPublies, besoinsOuverts, derniersProjets, besoinsRecents);
    }
}
