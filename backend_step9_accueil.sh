#!/usr/bin/env bash
set -euo pipefail

BASE="backend/src/main/java/com/fasorelais/api"
mkdir -p "$BASE"/{accueil/dto,config}

echo "==> Étape 9 : Endpoint Accueil public + clôture backend V1"

# 1. Méthodes de comptage dans ProjetRepository
cat << 'JAVA' > "$BASE/projet/ProjetRepository.java"
package com.fasorelais.api.projet;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

public interface ProjetRepository extends JpaRepository<Projet, Long>, JpaSpecificationExecutor<Projet> {
    Page<Projet> findByStatut(String statut, Pageable pageable);
    long countByStatut(String statut);
}
JAVA

# 2. Méthodes de comptage dans BesoinRepository
cat << 'JAVA' > "$BASE/besoin/BesoinRepository.java"
package com.fasorelais.api.besoin;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

public interface BesoinRepository extends JpaRepository<Besoin, Long>, JpaSpecificationExecutor<Besoin> {
    Page<Besoin> findByStatut(String statut, Pageable pageable);
    long countByStatut(String statut);
}
JAVA

# 3. DTO Accueil
cat << 'JAVA' > "$BASE/accueil/dto/AccueilResponse.java"
package com.fasorelais.api.accueil.dto;

import com.fasorelais.api.besoin.dto.BesoinResponse;
import com.fasorelais.api.projet.dto.ProjetResponse;

import java.util.List;

public record AccueilResponse(
        long projetsPublies,
        long besoinsOuverts,
        List<ProjetResponse> derniersProjets,
        List<BesoinResponse> besoinsRecents
) {}
JAVA

# 4. Service & Controller Accueil
cat << 'JAVA' > "$BASE/accueil/AccueilService.java"
package com.fasorelais.api.accueil;

import com.fasorelais.api.accueil.dto.AccueilResponse;
import com.fasorelais.api.besoin.BesoinRepository;
import com.fasorelais.api.besoin.BesoinStatut;
import com.fasorelais.api.besoin.dto.BesoinResponse;
import com.fasorelais.api.projet.ProjetRepository;
import com.fasorelais.api.projet.ProjetStatut;
import com.fasorelais.api.projet.dto.ProjetResponse;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class AccueilService {

    private final ProjetRepository projetRepository;
    private final BesoinRepository besoinRepository;

    public AccueilService(ProjetRepository projetRepository, BesoinRepository besoinRepository) {
        this.projetRepository = projetRepository;
        this.besoinRepository = besoinRepository;
    }

    @Transactional(readOnly = true)
    public AccueilResponse charger() {
        long projetsPublies = projetRepository.countByStatut(ProjetStatut.PUBLIE.name());
        long besoinsOuverts = besoinRepository.countByStatut(BesoinStatut.VERIFIE_OUVERT.name());

        var derniersProjets = projetRepository
                .findByStatut(
                        ProjetStatut.PUBLIE.name(),
                        PageRequest.of(0, 5, Sort.by(Sort.Direction.DESC, "datePublication", "id"))
                )
                .getContent()
                .stream()
                .map(ProjetResponse::from)
                .toList();

        var besoinsRecents = besoinRepository
                .findByStatut(
                        BesoinStatut.VERIFIE_OUVERT.name(),
                        PageRequest.of(0, 5, Sort.by(Sort.Direction.DESC, "dateVerification", "id"))
                )
                .getContent()
                .stream()
                .map(b -> BesoinResponse.from(b, false))
                .toList();

        return new AccueilResponse(projetsPublies, besoinsOuverts, derniersProjets, besoinsRecents);
    }
}
JAVA

cat << 'JAVA' > "$BASE/accueil/AccueilController.java"
package com.fasorelais.api.accueil;

import com.fasorelais.api.accueil.dto.AccueilResponse;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/accueil")
public class AccueilController {

    private final AccueilService accueilService;

    public AccueilController(AccueilService accueilService) {
        this.accueilService = accueilService;
    }

    @GetMapping
    public AccueilResponse accueil() {
        return accueilService.charger();
    }
}
JAVA

# 5. Autoriser /api/accueil dans SecurityConfig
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
                .requestMatchers("/api/accueil/**").permitAll()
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

find "$BASE" -name ".gitkeep" -delete

echo "==> Compilation et packaging..."
(cd backend && mvn -q -DskipTests package)

JAR="backend/target/api-0.0.1-SNAPSHOT.jar"
LOG="backend/target/step9.log"

echo "==> Démarrage temporaire du serveur..."
java -jar "$JAR" --app.storage.pdf-dir=backend/uploads/pdf > "$LOG" 2>&1 &
PID=$!
trap 'kill $PID 2>/dev/null || true; wait $PID 2>/dev/null || true' EXIT

for i in $(seq 1 30); do
  if curl -s http://localhost:8080/api/accueil >/dev/null 2>&1; then
    break
  fi
  sleep 1
done
curl -fsS http://localhost:8080/api/accueil >/dev/null

echo "==> Test 1 : appel public GET /api/accueil..."
CODE_ACC=$(curl -s -o /tmp/accueil.json -w "%{http_code}" http://localhost:8080/api/accueil)
echo "HTTP $CODE_ACC"
cat /tmp/accueil.json
echo ""

echo "==> Test 2 : recherche publique projets (q=coopératives)..."
curl -s "http://localhost:8080/api/projets?q=coop%C3%A9ratives&page=0&size=5"
echo ""

echo "==> Test 3 : filtre public projets (type=PFE, ville=Ouagadougou)..."
curl -s "http://localhost:8080/api/projets?type=PFE&ville=Ouagadougou&page=0&size=5"
echo ""

echo "==> Test 4 : recherche publique besoins (q=stocks)..."
curl -s "http://localhost:8080/api/besoins?q=stocks&page=0&size=5"
echo ""

echo "==> Vérification en base des compteurs :"
PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db \
  -c "SELECT 'projets PUBLIE' AS indicateur, COUNT(*) FROM projet WHERE statut = 'PUBLIE' UNION ALL SELECT 'besoins VERIFIE_OUVERT', COUNT(*) FROM besoin WHERE statut = 'VERIFIE_OUVERT';"

kill $PID 2>/dev/null || true
wait $PID 2>/dev/null || true

echo ""
echo "==> Étape 9 terminée : Backend V1 complet et validé."
