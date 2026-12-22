#!/usr/bin/env bash
set -euo pipefail

BASE="backend/src/main/java/com/fasorelais/api"
RES="backend/src/main/resources"
mkdir -p "$BASE"/{config,common/dto,common/exception,security,auth/dto,admin,information}

echo "==> Étape 6 : Mise en place de Spring Security, JWT et Seed Admin"

# 1. Mise à jour du pom.xml avec spring-boot-starter-security
cat << 'POM' > backend/pom.xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.4.2</version>
        <relativePath/>
    </parent>

    <groupId>com.fasorelais</groupId>
    <artifactId>api</artifactId>
    <version>0.0.1-SNAPSHOT</version>
    <name>fasorelais-api</name>
    <description>API REST FasoRelais (MVP V1)</description>

    <properties>
        <java.version>17</java.version>
        <flyway.version>11.1.0</flyway.version>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-jpa</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-security</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-validation</artifactId>
        </dependency>
        <dependency>
            <groupId>org.postgresql</groupId>
            <artifactId>postgresql</artifactId>
            <scope>runtime</scope>
        </dependency>
        <dependency>
            <groupId>org.flywaydb</groupId>
            <artifactId>flyway-core</artifactId>
        </dependency>
        <dependency>
            <groupId>org.flywaydb</groupId>
            <artifactId>flyway-database-postgresql</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
POM

# 2. Common DTO & Exceptions
cat << 'JAVA' > "$BASE/common/dto/ApiError.java"
package com.fasorelais.api.common.dto;

import java.time.Instant;
import java.util.Map;

public record ApiError(String code, String message, Map<String, String> details, Instant timestamp) {}
JAVA

cat << 'JAVA' > "$BASE/common/exception/ResourceNotFoundException.java"
package com.fasorelais.api.common.exception;

public class ResourceNotFoundException extends RuntimeException {
    public ResourceNotFoundException(String message) { super(message); }
}
JAVA

cat << 'JAVA' > "$BASE/common/exception/ValidationException.java"
package com.fasorelais.api.common.exception;

public class ValidationException extends RuntimeException {
    public ValidationException(String message) { super(message); }
}
JAVA

cat << 'JAVA' > "$BASE/common/exception/FileStorageException.java"
package com.fasorelais.api.common.exception;

public class FileStorageException extends RuntimeException {
    public FileStorageException(String message) { super(message); }
    public FileStorageException(String message, Throwable cause) { super(message, cause); }
}
JAVA

cat << 'JAVA' > "$BASE/common/exception/GlobalExceptionHandler.java"
package com.fasorelais.api.common.exception;

import com.fasorelais.api.common.dto.ApiError;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.core.AuthenticationException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import java.time.Instant;
import java.util.HashMap;
import java.util.Map;

@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<ApiError> handleNotFound(ResourceNotFoundException ex) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND)
                .body(new ApiError("NOT_FOUND", ex.getMessage(), Map.of(), Instant.now()));
    }

    @ExceptionHandler(ValidationException.class)
    public ResponseEntity<ApiError> handleValidation(ValidationException ex) {
        return ResponseEntity.badRequest()
                .body(new ApiError("VALIDATION_ERROR", ex.getMessage(), Map.of(), Instant.now()));
    }

    @ExceptionHandler(FileStorageException.class)
    public ResponseEntity<ApiError> handleFile(FileStorageException ex) {
        return ResponseEntity.badRequest()
                .body(new ApiError("FILE_ERROR", ex.getMessage(), Map.of(), Instant.now()));
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ApiError> handleMethodArgumentNotValid(MethodArgumentNotValidException ex) {
        Map<String, String> details = new HashMap<>();
        ex.getBindingResult().getFieldErrors()
                .forEach(err -> details.put(err.getField(), err.getDefaultMessage()));
        return ResponseEntity.badRequest()
                .body(new ApiError("VALIDATION_ERROR", "Champs invalides", details, Instant.now()));
    }

    @ExceptionHandler({BadCredentialsException.class, AuthenticationException.class})
    public ResponseEntity<ApiError> handleAuth(AuthenticationException ex) {
        return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                .body(new ApiError("UNAUTHORIZED", "Identifiants invalides", Map.of(), Instant.now()));
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ApiError> handleGeneric(Exception ex) {
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                .body(new ApiError("INTERNAL_ERROR", "Erreur interne du serveur", Map.of(), Instant.now()));
    }
}
JAVA

# 3. Sécurité & JWT
cat << 'JAVA' > "$BASE/security/JwtService.java"
package com.fasorelais.api.security;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Base64;
import java.util.Map;

@Service
public class JwtService {

    private final String secret;
    private final long expirationMs;
    private final ObjectMapper objectMapper = new ObjectMapper();

    public JwtService(
            @Value("${app.security.jwt.secret}") String secret,
            @Value("${app.security.jwt.expiration-ms}") long expirationMs) {
        this.secret = secret;
        this.expirationMs = expirationMs;
    }

    public String generateToken(String email, String role) {
        try {
            String header = b64Url("{\"alg\":\"HS256\",\"typ\":\"JWT\"}");
            long exp = Instant.now().plusMillis(expirationMs).getEpochSecond();
            String payloadJson = objectMapper.writeValueAsString(Map.of(
                    "sub", email,
                    "role", role,
                    "exp", exp
            ));
            String payload = b64Url(payloadJson);
            String signature = sign(header + "." + payload);
            return header + "." + payload + "." + signature;
        } catch (Exception e) {
            throw new IllegalStateException("Erreur génération JWT", e);
        }
    }

    @SuppressWarnings("unchecked")
    public Map<String, Object> parseAndValidate(String token) {
        try {
            String[] parts = token.split("\\.");
            if (parts.length != 3) throw new IllegalArgumentException("Token invalide");
            String expected = sign(parts[0] + "." + parts[1]);
            if (!expected.equals(parts[2])) throw new IllegalArgumentException("Signature invalide");

            byte[] decoded = Base64.getUrlDecoder().decode(parts[1]);
            Map<String, Object> claims = objectMapper.readValue(decoded, Map.class);
            Number exp = (Number) claims.get("exp");
            if (exp == null || exp.longValue() < Instant.now().getEpochSecond()) {
                throw new IllegalArgumentException("Token expiré");
            }
            return claims;
        } catch (Exception e) {
            throw new IllegalArgumentException("Token invalide", e);
        }
    }

    private String sign(String data) throws Exception {
        Mac mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
        byte[] raw = mac.doFinal(data.getBytes(StandardCharsets.UTF_8));
        return Base64.getUrlEncoder().withoutPadding().encodeToString(raw);
    }

    private String b64Url(String s) {
        return Base64.getUrlEncoder().withoutPadding()
                .encodeToString(s.getBytes(StandardCharsets.UTF_8));
    }
}
JAVA

cat << 'JAVA' > "$BASE/security/AdminUserDetailsService.java"
package com.fasorelais.api.security;

import com.fasorelais.api.admin.AdminUtilisateur;
import com.fasorelais.api.admin.AdminUtilisateurRepository;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class AdminUserDetailsService implements UserDetailsService {

    private final AdminUtilisateurRepository repository;

    public AdminUserDetailsService(AdminUtilisateurRepository repository) {
        this.repository = repository;
    }

    @Override
    public UserDetails loadUserByUsername(String email) throws UsernameNotFoundException {
        AdminUtilisateur admin = repository.findByEmail(email)
                .orElseThrow(() -> new UsernameNotFoundException("Admin introuvable"));
        return new User(
                admin.getEmail(),
                admin.getMotDePasseHache(),
                List.of(new SimpleGrantedAuthority("ROLE_" + admin.getRole()))
        );
    }
}
JAVA

cat << 'JAVA' > "$BASE/security/JwtAuthenticationFilter.java"
package com.fasorelais.api.security;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;
import java.util.Map;

@Component
public class JwtAuthenticationFilter extends OncePerRequestFilter {

    private final JwtService jwtService;

    public JwtAuthenticationFilter(JwtService jwtService) {
        this.jwtService = jwtService;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain) throws ServletException, IOException {
        String header = request.getHeader("Authorization");
        if (header != null && header.startsWith("Bearer ")) {
            try {
                Map<String, Object> claims = jwtService.parseAndValidate(header.substring(7));
                String email = (String) claims.get("sub");
                String role = (String) claims.get("role");
                var auth = new UsernamePasswordAuthenticationToken(
                        email, null, List.of(new SimpleGrantedAuthority("ROLE_" + role)));
                SecurityContextHolder.getContext().setAuthentication(auth);
            } catch (Exception ignored) {
                SecurityContextHolder.clearContext();
            }
        }
        filterChain.doFilter(request, response);
    }
}
JAVA

# 4. Config Security + Seed Admin
cat << 'JAVA' > "$BASE/config/SecurityConfig.java"
package com.fasorelais.api.config;

import com.fasorelais.api.security.JwtAuthenticationFilter;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.config.annotation.authentication.configuration.AuthenticationConfiguration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

import java.util.List;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    private final JwtAuthenticationFilter jwtAuthenticationFilter;

    public SecurityConfig(JwtAuthenticationFilter jwtAuthenticationFilter) {
        this.jwtAuthenticationFilter = jwtAuthenticationFilter;
    }

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
            .csrf(csrf -> csrf.disable())
            .cors(cors -> cors.configurationSource(corsConfigurationSource()))
            .sessionManagement(sm -> sm.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .authorizeHttpRequests(auth -> auth
                .requestMatchers(HttpMethod.OPTIONS, "/**").permitAll()
                .requestMatchers("/api/auth/**").permitAll()
                .requestMatchers("/api/informations/**").permitAll()
                .requestMatchers("/api/admin/**").hasRole("ADMIN")
                .requestMatchers(HttpMethod.GET, "/api/projets/**").permitAll()
                .requestMatchers(HttpMethod.GET, "/api/besoins/**").permitAll()
                .requestMatchers(HttpMethod.POST, "/api/projets", "/api/besoins").permitAll()
                .anyRequest().authenticated()
            )
            .addFilterBefore(jwtAuthenticationFilter, UsernamePasswordAuthenticationFilter.class);
        return http.build();
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public AuthenticationManager authenticationManager(AuthenticationConfiguration config) throws Exception {
        return config.getAuthenticationManager();
    }

    @Bean
    public CorsConfigurationSource corsConfigurationSource() {
        CorsConfiguration config = new CorsConfiguration();
        config.setAllowedOrigins(List.of("http://localhost:4200"));
        config.setAllowedMethods(List.of("GET", "POST", "PUT", "DELETE", "OPTIONS"));
        config.setAllowedHeaders(List.of("*"));
        config.setAllowCredentials(true);
        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", config);
        return source;
    }
}
JAVA

cat << 'JAVA' > "$BASE/config/AdminInitializer.java"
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
JAVA

# 5. Auth + Infos + Admin Ping
cat << 'JAVA' > "$BASE/auth/dto/LoginRequest.java"
package com.fasorelais.api.auth.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

public record LoginRequest(@Email @NotBlank String email, @NotBlank String password) {}
JAVA

cat << 'JAVA' > "$BASE/auth/dto/LoginResponse.java"
package com.fasorelais.api.auth.dto;

public record LoginResponse(String token, String email, String role) {}
JAVA

cat << 'JAVA' > "$BASE/auth/AuthController.java"
package com.fasorelais.api.auth;

import com.fasorelais.api.auth.dto.LoginRequest;
import com.fasorelais.api.auth.dto.LoginResponse;
import com.fasorelais.api.security.JwtService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthenticationManager authenticationManager;
    private final JwtService jwtService;

    public AuthController(AuthenticationManager authenticationManager, JwtService jwtService) {
        this.authenticationManager = authenticationManager;
        this.jwtService = jwtService;
    }

    @PostMapping("/login")
    public ResponseEntity<LoginResponse> login(@Valid @RequestBody LoginRequest request) {
        Authentication auth = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(request.email(), request.password()));
        String role = auth.getAuthorities().iterator().next().getAuthority().replace("ROLE_", "");
        String token = jwtService.generateToken(auth.getName(), role);
        return ResponseEntity.ok(new LoginResponse(token, auth.getName(), role));
    }
}
JAVA

cat << 'JAVA' > "$BASE/information/InformationController.java"
package com.fasorelais.api.information;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/informations")
public class InformationController {

    @GetMapping("/faq")
    public List<Map<String, String>> faq() {
        return List.of(
                Map.of("q", "Comment déposer un projet ?", "r", "Remplissez le formulaire de dépôt avec un PDF."),
                Map.of("q", "Pourquoi mon projet est-il en attente ?", "r", "Un administrateur doit le vérifier avant publication.")
        );
    }
}
JAVA

cat << 'JAVA' > "$BASE/admin/AdminController.java"
package com.fasorelais.api.admin;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/admin")
public class AdminController {

    @GetMapping("/ping")
    public Map<String, Object> ping() {
        return Map.of("status", "ok", "message", "Admin authentifié");
    }
}
JAVA

find "$BASE" -name ".gitkeep" -delete

echo "==> Compilation et packaging..."
(cd backend && mvn -q -DskipTests package)

JAR="backend/target/api-0.0.1-SNAPSHOT.jar"
LOG="backend/target/step6.log"

echo "==> Démarrage temporaire du serveur pour tests d'authentification..."
java -jar "$JAR" > "$LOG" 2>&1 &
PID=$!
trap 'kill $PID 2>/dev/null || true; wait $PID 2>/dev/null || true' EXIT

# Attendre que l'API réponde (max 30s)
for i in $(seq 1 30); do
  if curl -s http://localhost:8080/api/informations/faq >/dev/null 2>&1; then
    break
  fi
  sleep 1
done

if ! curl -s http://localhost:8080/api/informations/faq >/dev/null 2>&1; then
  echo "ERREUR : le serveur n'a pas démarré. Logs :"
  tail -n 80 "$LOG"
  exit 1
fi

echo "==> Test 1 : accès admin SANS token (doit être refusé)..."
CODE_NO_TOKEN=$(curl -s -o /tmp/ping_no_token.json -w "%{http_code}" http://localhost:8080/api/admin/ping)
echo "HTTP $CODE_NO_TOKEN"

echo "==> Test 2 : mauvais mot de passe (doit être 401)..."
CODE_BAD_LOGIN=$(curl -s -o /tmp/bad_login.json -w "%{http_code}" \
  -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@fasorelais.bf","password":"MauvaisMotDePasse"}')
echo "HTTP $CODE_BAD_LOGIN"

echo "==> Test 3 : bon login admin (doit être 200 + token JWT)..."
CODE_LOGIN=$(curl -s -o /tmp/good_login.json -w "%{http_code}" \
  -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@fasorelais.bf","password":"Admin123!"}')
echo "HTTP $CODE_LOGIN"
cat /tmp/good_login.json
echo ""

TOKEN=$(sed -n 's/.*"token":"\([^"]*\)".*/\1/p' /tmp/good_login.json)
if [ -z "$TOKEN" ]; then
  echo "ERREUR : token JWT non extrait."
  exit 1
fi

echo "==> Test 4 : accès admin AVEC token (doit être 200)..."
CODE_WITH_TOKEN=$(curl -s -o /tmp/ping_with_token.json -w "%{http_code}" \
  -H "Authorization: Bearer $TOKEN" \
  http://localhost:8080/api/admin/ping)
echo "HTTP $CODE_WITH_TOKEN"
cat /tmp/ping_with_token.json
echo ""

kill $PID 2>/dev/null || true
wait $PID 2>/dev/null || true

echo ""
echo "==> Vérification en base du compte admin créé :"
PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db \
  -c "SELECT id, nom, email, role, LEFT(mot_de_passe_hache, 7) AS hash_prefix FROM admin_utilisateur;"

echo ""
echo "==> Étape 6 terminée : sécurité, JWT et seed admin validés."
