import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { Router, RouterLink } from '@angular/router';
import { AuthService } from '../../../core/services/auth.service';
@Component({
  selector:'app-inscription', standalone:true, imports:[CommonModule,ReactiveFormsModule,RouterLink],
  template:`
  <div class="auth-shell"><div class="auth-card">
    <div class="auth-side">
      <div>
        <div class="fr-brand text-white mb-3"><span class="fr-brand-mark"><i class="bi bi-people-fill"></i></span><span class="text-white">FasoRelais</span></div>
        <h2 class="h4 fw-bold mb-2">Rejoindre la communauté</h2>
        <p class="small opacity-75 mb-0">Créez votre compte pour déposer vos projets ou proposer un besoin terrain.</p>
      </div>
      <div class="small opacity-75"><i class="bi bi-check2-circle me-1 text-warning"></i>Gratuit · Étudiants, encadrants et structures</div>
    </div>
    <div class="auth-form-side">
      <h1 class="h5 fw-bold font-heading mb-1">Créer un compte</h1>
      <p class="small text-secondary mb-4">Renseignez vos informations pour commencer.</p>
      <form [formGroup]="form" (ngSubmit)="submit()">
        <div class="mb-3"><label class="form-label">Vous êtes</label>
          <select class="form-select" formControlName="role">
            <option value="ETUDIANT">Étudiant(e) / Porteur de projet</option>
            <option value="STRUCTURE">Structure / Entreprise / Coopérative</option>
            <option value="ENCADRANT">Enseignant(e) / Encadrant(e)</option>
          </select>
        </div>
        <div class="mb-3"><label class="form-label">Nom complet ou Structure</label><input class="form-control" formControlName="nom" placeholder="Ex: Idrissa Yameogo"/></div>
        <div class="mb-3"><label class="form-label">Adresse e-mail</label><input type="email" class="form-control" formControlName="email" placeholder="exemple@domaine.bf"/></div>
        <div class="mb-3"><label class="form-label">Mot de passe</label><input type="password" class="form-control" formControlName="password" placeholder="6 caractères minimum"/></div>
        <div *ngIf="error" class="alert alert-danger py-2 small">{{ error }}</div>
        <button class="btn btn-yellow w-100 py-2 fw-bold mb-3" [disabled]="form.invalid || loading">{{ loading ? 'Création...' : 'Créer mon compte' }}</button>
        <div class="text-center small text-secondary">Déjà un compte ? <a routerLink="/connexion" class="fw-semibold text-dark text-decoration-underline ms-1">Se connecter</a></div>
      </form>
    </div>
  </div></div>`
})
export class InscriptionComponent {
  form=this.fb.group({ role:['ETUDIANT',Validators.required], nom:['',[Validators.required,Validators.minLength(2)]], email:['',[Validators.required,Validators.email]], password:['',[Validators.required,Validators.minLength(6)]] });
  loading=false; error='';
  constructor(private fb:FormBuilder, private auth:AuthService, private router:Router){}
  submit(){ if(this.form.invalid)return; this.loading=true; this.error='';
    this.auth.register(this.form.getRawValue() as any).subscribe({
      next:()=>{ this.loading=false; this.router.navigate(['/catalogue']); },
      error:(e)=>{ this.error=e.message||'Erreur création compte'; this.loading=false; }
    });
  }
}
