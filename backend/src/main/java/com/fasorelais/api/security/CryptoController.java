package com.fasorelais.api.security;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/crypto")
public class CryptoController {

    private final AsymmetricCryptoService crypto;

    public CryptoController(AsymmetricCryptoService crypto) {
        this.crypto = crypto;
    }

    @GetMapping("/public-keys")
    public Map<String, Object> publicKeys() {
        return Map.of(
                "algorithme_signature", "Ed25519",
                "algorithme_chiffrement", "X25519 + HKDF-SHA256 + AES-256-GCM",
                "algorithme_mot_de_passe", "BLAKE2b-512 salé et itéré",
                "ed25519_public_key", crypto.getEd25519PublicKeyBase64(),
                "x25519_public_key", crypto.getX25519PublicKeyBase64()
        );
    }
}
