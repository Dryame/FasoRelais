package com.fasorelais.api.security;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.Base64;
import java.util.Map;

@Service
public class JwtService {

    private final long expirationMs;
    private final ObjectMapper objectMapper = new ObjectMapper();
    private final AsymmetricCryptoService crypto;

    public JwtService(@Value("${app.security.jwt.expiration-ms:86400000}") long expirationMs,
                      AsymmetricCryptoService crypto) {
        this.expirationMs = expirationMs;
        this.crypto = crypto;
    }

    public String generateToken(String email, String role) {
        try {
            String header = b64Url("{\"alg\":\"EdDSA\",\"typ\":\"JWT\"}");
            long exp = Instant.now().plusMillis(expirationMs).getEpochSecond();
            String payloadJson = objectMapper.writeValueAsString(Map.of(
                    "sub", email, "role", role, "exp", exp
            ));
            String payload = b64Url(payloadJson);
            String signingInput = header + "." + payload;
            byte[] sig = crypto.signEd25519(signingInput.getBytes(java.nio.charset.StandardCharsets.UTF_8));
            String signature = Base64.getUrlEncoder().withoutPadding().encodeToString(sig);
            return signingInput + "." + signature;
        } catch (Exception e) {
            throw new IllegalStateException("Erreur génération JWT", e);
        }
    }

    @SuppressWarnings("unchecked")
    public Map<String, Object> parseAndValidate(String token) {
        try {
            String[] parts = token.split("\\.");
            if (parts.length != 3) throw new IllegalArgumentException("Token invalide");
            byte[] sig = Base64.getUrlDecoder().decode(parts[2]);
            String signingInput = parts[0] + "." + parts[1];
            if (!crypto.verifyEd25519(signingInput.getBytes(java.nio.charset.StandardCharsets.UTF_8), sig)) {
                throw new IllegalArgumentException("Signature Ed25519 invalide");
            }
            byte[] decoded = Base64.getUrlDecoder().decode(parts[1]);
            Map<String, Object> claims = objectMapper.readValue(decoded, Map.class);
            Number exp = (Number) claims.get("exp");
            if (exp == null || exp.longValue() < Instant.now().getEpochSecond()) {
                throw new IllegalArgumentException("Token expiré");
            }
            return claims;
        } catch (Exception e) {
            throw new IllegalArgumentException("Token invalide", e);
        }
    }

    private String b64Url(String s) {
        return Base64.getUrlEncoder().withoutPadding()
                .encodeToString(s.getBytes(java.nio.charset.StandardCharsets.UTF_8));
    }
}
