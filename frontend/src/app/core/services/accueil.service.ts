import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { AccueilResponse } from '../models/accueil.model';

@Injectable({ providedIn: 'root' })
export class AccueilService {
  constructor(private http: HttpClient) {}

  charger(): Observable<AccueilResponse> {
    return this.http.get<AccueilResponse>(`${environment.apiUrl}/accueil`);
  }
}
