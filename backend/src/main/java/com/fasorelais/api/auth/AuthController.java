package com.fasorelais.api.auth;
import com.fasorelais.api.admin.AdminUtilisateur;
import com.fasorelais.api.admin.AdminUtilisateurRepository;
import com.fasorelais.api.auth.dto.LoginRequest;
import com.fasorelais.api.auth.dto.LoginResponse;
import com.fasorelais.api.auth.dto.RegisterRequest;
import com.fasorelais.api.common.exception.ValidationException;
import com.fasorelais.api.security.JwtService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;
@RestController
@RequestMapping("/api/auth")
public class AuthController {
  private final AuthenticationManager authenticationManager;
  private final JwtService jwtService;
  private final AdminUtilisateurRepository utilisateurRepository;
  private final PasswordEncoder passwordEncoder;
  public AuthController(AuthenticationManager authenticationManager, JwtService jwtService, AdminUtilisateurRepository utilisateurRepository, PasswordEncoder passwordEncoder){
    this.authenticationManager=authenticationManager; this.jwtService=jwtService; this.utilisateurRepository=utilisateurRepository; this.passwordEncoder=passwordEncoder;
  }
  @PostMapping("/login")
  public LoginResponse login(@Valid @RequestBody LoginRequest request){
    Authentication auth=authenticationManager.authenticate(new UsernamePasswordAuthenticationToken(request.email(),request.password()));
    String role=auth.getAuthorities().iterator().next().getAuthority().replace("ROLE_","");
    return new LoginResponse(jwtService.generateToken(auth.getName(),role),auth.getName(),role);
  }
  @PostMapping("/register") @ResponseStatus(HttpStatus.CREATED)
  public LoginResponse register(@Valid @RequestBody RegisterRequest request){
    String email=request.email().trim().toLowerCase();
    if(utilisateurRepository.findByEmail(email).isPresent()) throw new ValidationException("Un compte existe déjà avec cet e-mail.");
    AdminUtilisateur u=new AdminUtilisateur();
    u.setNom(request.nom().trim()); u.setEmail(email); u.setMotDePasseHache(passwordEncoder.encode(request.password()));
    u.setRole(request.role()==null?"ETUDIANT":request.role());
    utilisateurRepository.save(u);
    return new LoginResponse(jwtService.generateToken(u.getEmail(),u.getRole()),u.getEmail(),u.getRole());
  }
}
