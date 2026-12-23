import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { Router, RouterLink } from '@angular/router';
import { AuthService } from '../../../core/services/auth.service';
@Component({
  selector:'app-admin-login', standalone:true, imports:[CommonModule,ReactiveFormsModule,RouterLink],
  template:`
  <div class="auth-shell"><div class="auth-card">
    <div class="auth-side">
      <div>
        <div class="fr-brand text-white mb-3"><span class="fr-brand-mark"><i class="bi bi-people-fill"></i></span><span class="text-white">FasoRelais</span></div>
        <h2 class="h4 fw-bold mb-2">Connectez-vous à votre espace</h2>
        <p class="small opacity-75 mb-0">Accédez au catalogue, aux besoins souverains et au suivi de vos dépôts.</p>
      </div>
      <div class="small opacity-75"><i class="bi bi-shield-check me-1 text-warning"></i>Validation humaine · Burkina Faso</div>
    </div>
    <div class="auth-form-side">
      <h1 class="h5 fw-bold font-heading mb-1">Connexion</h1>
      <p class="small text-secondary mb-4">Entrez vos identifiants pour continuer.</p>
      <form [formGroup]="form" (ngSubmit)="submit()">
        <div class="mb-3"><label class="form-label">Adresse e-mail</label><input type="email" class="form-control" formControlName="email" placeholder="exemple@fasorelais.bf"/></div>
        <div class="mb-3"><label class="form-label">Mot de passe</label><input type="password" class="form-control" formControlName="password" placeholder="••••••••"/></div>
        <div *ngIf="error" class="alert alert-danger py-2 small">{{ error }}</div>
        <button class="btn btn-yellow w-100 py-2 fw-bold mb-3" [disabled]="form.invalid || loading">{{ loading ? 'Connexion...' : 'Se connecter' }}</button>
        <div class="text-center small text-secondary">Pas encore de compte ? <a routerLink="/inscription" class="fw-semibold text-dark text-decoration-underline ms-1">Créer un compte</a></div>
      </form>
    </div>
  </div></div>`
})
export class AdminLoginComponent {
  form=this.fb.group({ email:['',[Validators.required,Validators.email]], password:['',Validators.required] });
  loading=false; error='';
  constructor(private fb:FormBuilder, private auth:AuthService, private router:Router){}
  submit(){ if(this.form.invalid)return; this.loading=true; this.error='';
    const {email,password}=this.form.getRawValue();
    this.auth.login({email:email!,password:password!}).subscribe({
      next:(res)=>{ this.loading=false; this.router.navigate([res.role==='ADMIN'?'/admin':'/catalogue']); },
      error:(e)=>{ this.error=e.message||'Identifiants invalides'; this.loading=false; }
    });
  }
}
