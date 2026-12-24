package com.fasorelais.api.security;

import jakarta.annotation.PostConstruct;
import org.bouncycastle.crypto.AsymmetricCipherKeyPair;
import org.bouncycastle.crypto.digests.SHA256Digest;
import org.bouncycastle.crypto.engines.AESEngine;
import org.bouncycastle.crypto.generators.Ed25519KeyPairGenerator;
import org.bouncycastle.crypto.generators.HKDFBytesGenerator;
import org.bouncycastle.crypto.generators.X25519KeyPairGenerator;
import org.bouncycastle.crypto.modes.GCMBlockCipher;
import org.bouncycastle.crypto.params.*;
import org.bouncycastle.crypto.agreement.X25519Agreement;
import org.bouncycastle.crypto.signers.Ed25519Signer;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.security.SecureRandom;
import java.util.Base64;

@Service
public class AsymmetricCryptoService {

    private final Path keyDir;
    private final SecureRandom random = new SecureRandom();

    private Ed25519PrivateKeyParameters edPrivate;
    private Ed25519PublicKeyParameters edPublic;

    private X25519PrivateKeyParameters xPrivate;
    private X25519PublicKeyParameters xPublic;

    public AsymmetricCryptoService(@Value("${app.crypto.key-dir:./keys}") String keyDir) {
        this.keyDir = Paths.get(keyDir).toAbsolutePath().normalize();
    }

    @PostConstruct
    public void init() {
        try {
            Files.createDirectories(keyDir);
            loadOrGenerateEd25519();
            loadOrGenerateX25519();
        } catch (Exception e) {
            throw new IllegalStateException("Impossible d'initialiser les clés cryptographiques", e);
        }
    }

    private void loadOrGenerateEd25519() throws Exception {
        Path privPath = keyDir.resolve("ed25519_private.b64");
        if (Files.exists(privPath)) {
            byte[] privBytes = Base64.getDecoder().decode(Files.readString(privPath).trim());
            edPrivate = new Ed25519PrivateKeyParameters(privBytes, 0);
            edPublic = edPrivate.generatePublicKey();
        } else {
            Ed25519KeyPairGenerator gen = new Ed25519KeyPairGenerator();
            gen.init(new Ed25519KeyGenerationParameters(random));
            AsymmetricCipherKeyPair pair = gen.generateKeyPair();
            edPrivate = (Ed25519PrivateKeyParameters) pair.getPrivate();
            edPublic = (Ed25519PublicKeyParameters) pair.getPublic();
            Files.writeString(privPath, Base64.getEncoder().encodeToString(edPrivate.getEncoded()));
            Files.writeString(keyDir.resolve("ed25519_public.b64"),
                    Base64.getEncoder().encodeToString(edPublic.getEncoded()));
        }
    }

    private void loadOrGenerateX25519() throws Exception {
        Path privPath = keyDir.resolve("x25519_private.b64");
        if (Files.exists(privPath)) {
            byte[] privBytes = Base64.getDecoder().decode(Files.readString(privPath).trim());
            xPrivate = new X25519PrivateKeyParameters(privBytes, 0);
            xPublic = xPrivate.generatePublicKey();
        } else {
            X25519KeyPairGenerator gen = new X25519KeyPairGenerator();
            gen.init(new X25519KeyGenerationParameters(random));
            AsymmetricCipherKeyPair pair = gen.generateKeyPair();
            xPrivate = (X25519PrivateKeyParameters) pair.getPrivate();
            xPublic = (X25519PublicKeyParameters) pair.getPublic();
            Files.writeString(privPath, Base64.getEncoder().encodeToString(xPrivate.getEncoded()));
            Files.writeString(keyDir.resolve("x25519_public.b64"),
                    Base64.getEncoder().encodeToString(xPublic.getEncoded()));
        }
    }

    // ---------- Ed25519 : signature / vérification ----------
    public byte[] signEd25519(byte[] data) {
        Ed25519Signer signer = new Ed25519Signer();
        signer.init(true, edPrivate);
        signer.update(data, 0, data.length);
        return signer.generateSignature();
    }

    public boolean verifyEd25519(byte[] data, byte[] signature) {
        try {
            Ed25519Signer signer = new Ed25519Signer();
            signer.init(false, edPublic);
            signer.update(data, 0, data.length);
            return signer.verifySignature(signature);
        } catch (Exception e) {
            return false;
        }
    }

    public String signEd25519Base64(String text) {
        return Base64.getEncoder().encodeToString(signEd25519(text.getBytes(StandardCharsets.UTF_8)));
    }

    public boolean verifyEd25519Base64(String text, String signatureBase64) {
        try {
            return verifyEd25519(
                    text.getBytes(StandardCharsets.UTF_8),
                    Base64.getDecoder().decode(signatureBase64));
        } catch (Exception e) {
            return false;
        }
    }

    // ---------- X25519 + HKDF-SHA256 + AES-256-GCM ----------
    public String encryptX25519(String plaintext) {
        if (plaintext == null || plaintext.isBlank()) return plaintext;
        try {
            X25519KeyPairGenerator gen = new X25519KeyPairGenerator();
            gen.init(new X25519KeyGenerationParameters(random));
            AsymmetricCipherKeyPair ephemeral = gen.generateKeyPair();
            X25519PrivateKeyParameters ephPriv = (X25519PrivateKeyParameters) ephemeral.getPrivate();
            X25519PublicKeyParameters ephPub = (X25519PublicKeyParameters) ephemeral.getPublic();

            X25519Agreement agreement = new X25519Agreement();
            agreement.init(ephPriv);
            byte[] shared = new byte[agreement.getAgreementSize()];
            agreement.calculateAgreement(xPublic, shared, 0);

            byte[] salt = new byte[16];
            random.nextBytes(salt);

            HKDFBytesGenerator hkdf = new HKDFBytesGenerator(new SHA256Digest());
            hkdf.init(new HKDFParameters(shared, salt, null));
            byte[] okm = new byte[44]; // 32 key + 12 nonce
            hkdf.generateBytes(okm, 0, okm.length);

            byte[] key = new byte[32];
            byte[] nonce = new byte[12];
            System.arraycopy(okm, 0, key, 0, 32);
            System.arraycopy(okm, 32, nonce, 0, 12);

            byte[] plainBytes = plaintext.getBytes(StandardCharsets.UTF_8);
            GCMBlockCipher cipher = new GCMBlockCipher(AESEngine.newInstance());
            cipher.init(true, new AEADParameters(new KeyParameter(key), 128, nonce, null));
            byte[] out = new byte[cipher.getOutputSize(plainBytes.length)];
            int len = cipher.processBytes(plainBytes, 0, plainBytes.length, out, 0);
            cipher.doFinal(out, len);

            byte[] payload = new byte[32 + 16 + out.length];
            System.arraycopy(ephPub.getEncoded(), 0, payload, 0, 32);
            System.arraycopy(salt, 0, payload, 32, 16);
            System.arraycopy(out, 0, payload, 48, out.length);

            return "X25519v1:" + Base64.getEncoder().encodeToString(payload);
        } catch (Exception e) {
            throw new IllegalStateException("Erreur chiffrement X25519", e);
        }
    }

    public String decryptX25519(String ciphertext) {
        if (ciphertext == null || !ciphertext.startsWith("X25519v1:")) {
            return ciphertext; // compatibilité anciennes données en clair
        }
        try {
            byte[] payload = Base64.getDecoder().decode(ciphertext.substring("X25519v1:".length()));
            byte[] ephPubBytes = new byte[32];
            byte[] salt = new byte[16];
            byte[] enc = new byte[payload.length - 48];
            System.arraycopy(payload, 0, ephPubBytes, 0, 32);
            System.arraycopy(payload, 32, salt, 0, 16);
            System.arraycopy(payload, 48, enc, 0, enc.length);

            X25519PublicKeyParameters ephPub = new X25519PublicKeyParameters(ephPubBytes, 0);
            X25519Agreement agreement = new X25519Agreement();
            agreement.init(xPrivate);
            byte[] shared = new byte[agreement.getAgreementSize()];
            agreement.calculateAgreement(ephPub, shared, 0);

            HKDFBytesGenerator hkdf = new HKDFBytesGenerator(new SHA256Digest());
            hkdf.init(new HKDFParameters(shared, salt, null));
            byte[] okm = new byte[44];
            hkdf.generateBytes(okm, 0, okm.length);

            byte[] key = new byte[32];
            byte[] nonce = new byte[12];
            System.arraycopy(okm, 0, key, 0, 32);
            System.arraycopy(okm, 32, nonce, 0, 12);

            GCMBlockCipher cipher = new GCMBlockCipher(AESEngine.newInstance());
            cipher.init(false, new AEADParameters(new KeyParameter(key), 128, nonce, null));
            byte[] plain = new byte[cipher.getOutputSize(enc.length)];
            int len = cipher.processBytes(enc, 0, enc.length, plain, 0);
            cipher.doFinal(plain, len);
            return new String(plain, StandardCharsets.UTF_8);
        } catch (Exception e) {
            throw new IllegalStateException("Erreur déchiffrement X25519", e);
        }
    }

    public String getEd25519PublicKeyBase64() {
        return Base64.getEncoder().encodeToString(edPublic.getEncoded());
    }

    public String getX25519PublicKeyBase64() {
        return Base64.getEncoder().encodeToString(xPublic.getEncoded());
    }
}
