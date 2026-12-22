package com.fasorelais.api.besoin;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

public interface BesoinRepository extends JpaRepository<Besoin, Long>, JpaSpecificationExecutor<Besoin> {
    Page<Besoin> findByStatut(String statut, Pageable pageable);
    long countByStatut(String statut);
}
