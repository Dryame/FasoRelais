import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { PageResponse } from '../models/api.model';
import { Projet } from '../models/projet.model';

export interface ProjetFiltres {
  page?: number;
  size?: number;
  q?: string;
  type?: string;
  domaine?: string;
  specialite?: string;
  annee?: number | null;
  ville?: string;
  niveauComplexite?: string;
}

@Injectable({ providedIn: 'root' })
export class ProjetService {
  constructor(private http: HttpClient) {}

  listerPublies(filtres: ProjetFiltres = {}): Observable<PageResponse<Projet>> {
    let params = new HttpParams();
    Object.entries(filtres).forEach(([k, v]) => {
      if (v !== undefined && v !== null && v !== '') {
        params = params.set(k, String(v));
      }
    });
    return this.http.get<PageResponse<Projet>>(`${environment.apiUrl}/projets`, { params });
  }

  consulterPublie(id: number): Observable<Projet> {
    return this.http.get<Projet>(`${environment.apiUrl}/projets/${id}`);
  }

  deposer(formData: FormData): Observable<Projet> {
    return this.http.post<Projet>(`${environment.apiUrl}/projets`, formData);
  }

  pdfUrl(id: number): string {
    return `${environment.apiUrl}/projets/${id}/pdf`;
  }
}
