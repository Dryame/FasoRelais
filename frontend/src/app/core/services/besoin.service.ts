import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { PageResponse } from '../models/api.model';
import { Besoin } from '../models/besoin.model';

export interface BesoinDepotPayload {
  titre: string;
  probleme: string;
  lieu?: string;
  contraintes?: string;
  axeSouverainete?: string;
  structureNom: string;
  structureType: string;
  structureVille?: string;
  structureContact?: string;
  consentementAffichageCoordonnees: boolean;
}

@Injectable({ providedIn: 'root' })
export class BesoinService {
  constructor(private http: HttpClient) {}

  listerOuverts(page = 0, size = 12, q?: string, axe?: string): Observable<PageResponse<Besoin>> {
    let params = new HttpParams().set('page', page).set('size', size);
    if (q && q.trim()) params = params.set('q', q.trim());
    if (axe && axe.trim()) params = params.set('axe', axe.trim());
    return this.http.get<PageResponse<Besoin>>(`${environment.apiUrl}/besoins`, { params });
  }

  consulterOuvert(id: number): Observable<Besoin> {
    return this.http.get<Besoin>(`${environment.apiUrl}/besoins/${id}`);
  }

  deposer(payload: BesoinDepotPayload): Observable<Besoin> {
    return this.http.post<Besoin>(`${environment.apiUrl}/besoins`, payload);
  }
}
