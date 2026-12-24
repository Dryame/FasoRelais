package com.fasorelais.api.security;

import org.bouncycastle.crypto.digests.Blake2bDigest;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

/**
 * PasswordEncoder basé sur BLAKE2b-512 avec sel aléatoire et itérations
 * pour ralentir les attaques par force brute.
 * Format encodé : iterations$saltBase64$hashBase64 (préfixé {blake2b} par DelegatingPasswordEncoder).
 */
public class Blake2bPasswordEncoder implements PasswordEncoder {

    private static final int SALT_BYTES = 16;
    private static final int HASH_BYTES = 64; // 512 bits
    private static final int DEFAULT_ITERATIONS = 10_000;

    private final SecureRandom random = new SecureRandom();
    private final int iterations;

    public Blake2bPasswordEncoder() {
        this(DEFAULT_ITERATIONS);
    }

    public Blake2bPasswordEncoder(int iterations) {
        this.iterations = Math.max(iterations, 1_000);
    }

    @Override
    public String encode(CharSequence rawPassword) {
        if (rawPassword == null) {
            throw new IllegalArgumentException("Le mot de passe ne peut pas être null");
        }
        byte[] salt = new byte[SALT_BYTES];
        random.nextBytes(salt);
        byte[] digest = hash(rawPassword.toString(), salt, iterations);

        return iterations + "$"
                + Base64.getEncoder().encodeToString(salt) + "$"
                + Base64.getEncoder().encodeToString(digest);
    }

    @Override
    public boolean matches(CharSequence rawPassword, String encodedPassword) {
        if (rawPassword == null || encodedPassword == null) {
            return false;
        }
        String[] parts = encodedPassword.split("\\$");
        if (parts.length != 3) {
            return false;
        }
        try {
            int iter = Integer.parseInt(parts[0]);
            byte[] salt = Base64.getDecoder().decode(parts[1]);
            byte[] expected = Base64.getDecoder().decode(parts[2]);
            byte[] actual = hash(rawPassword.toString(), salt, iter);
            return MessageDigest.isEqual(expected, actual);
        } catch (Exception e) {
            return false;
        }
    }

    @Override
    public boolean upgradeEncoding(String encodedPassword) {
        if (encodedPassword == null) return true;
        String[] parts = encodedPassword.split("\\$");
        if (parts.length != 3) return true;
        try {
            return Integer.parseInt(parts[0]) < iterations;
        } catch (NumberFormatException e) {
            return true;
        }
    }

    private byte[] hash(String password, byte[] salt, int rounds) {
        byte[] pwBytes = password.getBytes(StandardCharsets.UTF_8);
        byte[] current = new byte[0];

        for (int i = 0; i < rounds; i++) {
            Blake2bDigest digest = new Blake2bDigest(HASH_BYTES * 8);
            if (i == 0) {
                digest.update(pwBytes, 0, pwBytes.length);
            } else {
                digest.update(current, 0, current.length);
            }
            digest.update(salt, 0, salt.length);
            current = new byte[HASH_BYTES];
            digest.doFinal(current, 0);
        }
        return current;
    }
}
