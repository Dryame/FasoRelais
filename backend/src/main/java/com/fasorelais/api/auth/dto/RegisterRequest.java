package com.fasorelais.api.auth.dto;
import jakarta.validation.constraints.*;
public record RegisterRequest(
  @NotBlank @Size(max=120) String nom,
  @Email @NotBlank @Size(max=180) String email,
  @NotBlank @Size(min=6, max=80) String password,
  @Pattern(regexp="ETUDIANT|STRUCTURE|ENCADRANT", message="Rôle invalide") String role
) {}
