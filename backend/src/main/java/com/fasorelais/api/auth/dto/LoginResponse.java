package com.fasorelais.api.auth.dto;

public record LoginResponse(String token, String email, String role) {}
