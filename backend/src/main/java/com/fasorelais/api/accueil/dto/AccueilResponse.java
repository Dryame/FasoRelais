package com.fasorelais.api.accueil.dto;

import com.fasorelais.api.besoin.dto.BesoinResponse;
import com.fasorelais.api.projet.dto.ProjetResponse;

import java.util.List;

public record AccueilResponse(
        long projetsPublies,
        long besoinsOuverts,
        List<ProjetResponse> derniersProjets,
        List<BesoinResponse> besoinsRecents
) {}
