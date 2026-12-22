package com.fasorelais.api.fichier;

import com.fasorelais.api.common.exception.FileStorageException;
import com.fasorelais.api.config.StorageProperties;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.*;
import java.util.UUID;

@Service
public class FichierService {

    private final StorageProperties storageProperties;
    private final PdfValidator pdfValidator;

    public FichierService(StorageProperties storageProperties, PdfValidator pdfValidator) {
        this.storageProperties = storageProperties;
        this.pdfValidator = pdfValidator;
    }

    public StoredPdf storePdf(MultipartFile file) {
        pdfValidator.validate(file);
        try {
            Path root = rootDir();
            Files.createDirectories(root);
            String filename = UUID.randomUUID() + ".pdf";
            Path target = root.resolve(filename).normalize();
            if (!target.startsWith(root)) {
                throw new FileStorageException("Chemin de stockage invalide.");
            }
            try (InputStream in = file.getInputStream()) {
                Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
            }
            return new StoredPdf(filename, file.getSize());
        } catch (IOException e) {
            throw new FileStorageException("Erreur lors de l'enregistrement du PDF.", e);
        }
    }

    public Path resolve(String filename) {
        Path root = rootDir();
        Path target = root.resolve(filename).normalize();
        if (!target.startsWith(root)) {
            throw new FileStorageException("Accès fichier invalide.");
        }
        if (!Files.exists(target)) {
            throw new FileStorageException("Fichier PDF introuvable.");
        }
        return target;
    }

    public void deleteQuietly(String filename) {
        if (filename == null) return;
        try {
            Path root = rootDir();
            Path target = root.resolve(filename).normalize();
            if (target.startsWith(root)) {
                Files.deleteIfExists(target);
            }
        } catch (IOException ignored) {
        }
    }

    private Path rootDir() {
        return Paths.get(storageProperties.getPdfDir()).toAbsolutePath().normalize();
    }

    public record StoredPdf(String filename, long size) {}
}
