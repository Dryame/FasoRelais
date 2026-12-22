import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { Router } from '@angular/router';
import { AuthService } from '../../../core/services/auth.service';

@Component({
  selector: 'app-admin-login',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule],
  template: `
    <div class="page-wrap">
      <div class="fr-card p-4 p-md-5 mx-auto" style="max-width: 440px;">
        <div class="text-center mb-4">
          <div class="fr-brand-mark mx-auto mb-2" style="width:48px;height:48px;font-size:1.4rem;">
            <i class="bi bi-shield-lock"></i>
          </div>
          <h1 class="h5 fw-bold mb-1">Espace administration</h1>
          <p class="small text-secondary mb-0">Validation des projets et besoins terrain</p>
        </div>
        <form [formGroup]="form" (ngSubmit)="submit()">
          <div class="mb-3">
            <label class="form-label">Adresse e-mail</label>
            <input type="email" class="form-control" formControlName="email" autocomplete="username" />
          </div>
          <div class="mb-3">
            <label class="form-label">Mot de passe</label>
            <input type="password" class="form-control" formControlName="password" autocomplete="current-password" />
          </div>
          <div *ngIf="error" class="alert alert-danger py-2 small">{{ error }}</div>
          <button class="btn btn-primary w-100 py-2 fw-semibold" [disabled]="form.invalid || loading">
            {{ loading ? 'Connexion...' : 'Se connecter' }}
          </button>
        </form>
      </div>
    </div>
  `
})
export class AdminLoginComponent {
  form = this.fb.group({
    email: ['', [Validators.required, Validators.email]],
    password: ['', Validators.required]
  });
  loading = false;
  error = '';

  constructor(private fb: FormBuilder, private auth: AuthService, private router: Router) {}

  submit(): void {
    if (this.form.invalid) return;
    this.loading = true;
    this.error = '';
    this.auth.login(this.form.getRawValue() as any).subscribe({
      next: () => { this.loading = false; this.router.navigate(['/admin']); },
      error: (err) => { this.error = err.message || 'Identifiants invalides'; this.loading = false; }
    });
  }
}
