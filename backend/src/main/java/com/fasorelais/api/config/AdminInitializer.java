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
    private final PasswordEncoder passwordEncoder;
    private final String adminEmail;
    private final String adminPassword;

    public AdminInitializer(
            AdminUtilisateurRepository repository,
            PasswordEncoder passwordEncoder,
            @Value("${app.admin.email}") String adminEmail,
            @Value("${app.admin.password}") String adminPassword) {
        this.repository = repository;
        this.passwordEncoder = passwordEncoder;
        this.adminEmail = adminEmail;
        this.adminPassword = adminPassword;
    }

    @Override
    public void run(String... args) {
        if (repository.findByEmail(adminEmail).isEmpty()) {
            AdminUtilisateur admin = new AdminUtilisateur();
            admin.setNom("Administrateur");
            admin.setEmail(adminEmail);
            admin.setMotDePasseHache(passwordEncoder.encode(adminPassword));
            admin.setRole("ADMIN");
            repository.save(admin);
            System.out.println("==> Admin initial créé : " + adminEmail);
        }
    }
}
