package com.fasorelais.api.config;

import com.fasorelais.api.admin.AdminUtilisateur;
import com.fasorelais.api.admin.AdminUtilisateurRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

@Component
public class AdminInitializer implements CommandLineRunner {

    private final AdminUtilisateurRepository repository;
    private final PasswordEncoder encoder;
    private final String adminEmail;
    private final String adminPassword;

    public AdminInitializer(AdminUtilisateurRepository r,
                            PasswordEncoder e,
                            @Value("${app.admin.email}") String ae,
                            @Value("${app.admin.password}") String ap) {
        this.repository = r;
        this.encoder = e;
        this.adminEmail = ae;
        this.adminPassword = ap;
    }

    @Override
    public void run(String... args) {
        if (repository.findByEmail(adminEmail).isEmpty()) {
            AdminUtilisateur a = new AdminUtilisateur();
            a.setNom("Administrateur FasoRelais");
            a.setEmail(adminEmail);
            a.setMotDePasseHache(encoder.encode(adminPassword));
            a.setRole("ADMIN");
            repository.save(a);
        } else {
            migrerVersArgon2(adminEmail, adminPassword);
        }

        if (repository.findByEmail("yamidrissa@epo.gov.bf").isEmpty()) {
            AdminUtilisateur c = new AdminUtilisateur();
            c.setNom("Yameogo Idrissa");
            c.setEmail("yamidrissa@epo.gov.bf");
            c.setMotDePasseHache(encoder.encode("05818959"));
            c.setRole("ADMIN");
            repository.save(c);
        } else {
            migrerVersArgon2("yamidrissa@epo.gov.bf", "05818959");
        }
    }

    private void migrerVersArgon2(String email, String motDePasseClair) {
        repository.findByEmail(email).ifPresent(user -> {
            String hash = user.getMotDePasseHache();
            if (hash != null && (hash.startsWith("$2a$") || hash.startsWith("$2b$") || hash.startsWith("$2y$"))) {
                user.setMotDePasseHache(encoder.encode(motDePasseClair));
                repository.save(user);
                System.out.println("==> Mot de passe migré vers Argon2id : " + email);
            }
        });
    }
}
