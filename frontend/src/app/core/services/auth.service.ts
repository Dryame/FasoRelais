import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { BehaviorSubject, Observable, tap } from 'rxjs';
import { environment } from '../../../environments/environment';
import { LoginRequest, LoginResponse } from '../models/auth.model';

export interface RegisterRequest {
  nom: string;
  email: string;
  password: string;
  role: 'ETUDIANT' | 'STRUCTURE' | 'ENCADRANT';
}

@Injectable({ providedIn: 'root' })
export class AuthService {
  private readonly tokenKey = 'fasorelais_token';
  private readonly emailKey = 'fasorelais_email';
  private readonly roleKey = 'fasorelais_role';
  private readonly nomKey = 'fasorelais_nom';

  private loggedIn$ = new BehaviorSubject<boolean>(this.hasToken());

  constructor(private http: HttpClient) {}

  login(payload: LoginRequest): Observable<LoginResponse> {
    return this.http.post<LoginResponse>(`${environment.apiUrl}/auth/login`, payload).pipe(
      tap((res) => this.store(res, payload.email))
    );
  }

  register(payload: RegisterRequest): Observable<LoginResponse> {
    return this.http.post<LoginResponse>(`${environment.apiUrl}/auth/register`, payload).pipe(
      tap((res) => this.store(res, payload.nom))
    );
  }

  private store(res: LoginResponse, nom: string): void {
    localStorage.setItem(this.tokenKey, res.token);
    localStorage.setItem(this.emailKey, res.email);
    localStorage.setItem(this.roleKey, res.role);
    localStorage.setItem(this.nomKey, nom);
    this.loggedIn$.next(true);
  }

  logout(): void {
    localStorage.removeItem(this.tokenKey);
    localStorage.removeItem(this.emailKey);
    localStorage.removeItem(this.roleKey);
    localStorage.removeItem(this.nomKey);
    this.loggedIn$.next(false);
  }

  getToken(): string | null { return localStorage.getItem(this.tokenKey); }
  getEmail(): string | null { return localStorage.getItem(this.emailKey); }
  getNom(): string | null { return localStorage.getItem(this.nomKey); }
  isLoggedIn(): boolean { return this.hasToken(); }
  isAdmin(): boolean { return localStorage.getItem(this.roleKey) === 'ADMIN'; }

  private hasToken(): boolean {
    return !!localStorage.getItem(this.tokenKey);
  }
}
