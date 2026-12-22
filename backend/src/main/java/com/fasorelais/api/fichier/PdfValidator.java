package com.fasorelais.api.fichier;

import com.fasorelais.api.common.exception.FileStorageException;
import org.springframework.stereotype.Component;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;

@Component
public class PdfValidator {

    private static final long MAX_SIZE_BYTES = 10L * 1024 * 1024; // 10 Mo

    public void validate(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new FileStorageException("Le fichier PDF est obligatoire.");
        }
        if (file.getSize() > MAX_SIZE_BYTES) {
            throw new FileStorageException("Le fichier dépasse la taille maximale autorisée (10 Mo).");
        }
        String name = file.getOriginalFilename();
        if (name == null || !name.toLowerCase().endsWith(".pdf")) {
            throw new FileStorageException("Seuls les fichiers .pdf sont acceptés.");
        }
        String contentType = file.getContentType();
        if (contentType != null && !contentType.equalsIgnoreCase("application/pdf")
                && !contentType.equalsIgnoreCase("application/octet-stream")) {
            throw new FileStorageException("Type MIME invalide : application/pdf attendu.");
        }
        try (InputStream in = file.getInputStream()) {
            byte[] header = in.readNBytes(5);
            String magic = new String(header);
            if (!"%PDF-".equals(magic)) {
                throw new FileStorageException("Le contenu du fichier n'est pas un PDF valide.");
            }
        } catch (IOException e) {
            throw new FileStorageException("Impossible de lire le fichier envoyé.", e);
        }
    }
}
