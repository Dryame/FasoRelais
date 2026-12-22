package com.fasorelais.api.admin;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface AdminUtilisateurRepository extends JpaRepository<AdminUtilisateur, Long> {
    Optional<AdminUtilisateur> findByEmail(String email);
}
