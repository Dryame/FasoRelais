import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { PageResponse } from '../models/api.model';
import { Projet } from '../models/projet.model';
import { Besoin } from '../models/besoin.model';

@Injectable({ providedIn: 'root' })
export class AdminService {
  constructor(private http: HttpClient) {}

  projetsEnAttente(page = 0, size = 50): Observable<PageResponse<Projet>> {
    const params = new HttpParams().set('page', page).set('size', size);
    return this.http.get<PageResponse<Projet>>(`${environment.apiUrl}/admin/projets/en-attente`, { params });
  }

  validerProjet(id: number): Observable<Projet> {
    return this.http.post<Projet>(`${environment.apiUrl}/admin/projets/${id}/valider`, {});
  }

  refuserProjet(id: number, motif: string): Observable<Projet> {
    return this.http.post<Projet>(`${environment.apiUrl}/admin/projets/${id}/refuser`, { motif });
  }

  besoinsEnAttente(page = 0, size = 50): Observable<PageResponse<Besoin>> {
    const params = new HttpParams().set('page', page).set('size', size);
    return this.http.get<PageResponse<Besoin>>(`${environment.apiUrl}/admin/besoins/en-attente`, { params });
  }

  validerBesoin(id: number): Observable<Besoin> {
    return this.http.post<Besoin>(`${environment.apiUrl}/admin/besoins/${id}/valider`, {});
  }

  refuserBesoin(id: number, motif: string): Observable<Besoin> {
    return this.http.post<Besoin>(`${environment.apiUrl}/admin/besoins/${id}/refuser`, { motif });
  }
}
