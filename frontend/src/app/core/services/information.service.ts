import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';

export interface FaqItem {
  q: string;
  r: string;
}

@Injectable({ providedIn: 'root' })
export class InformationService {
  constructor(private http: HttpClient) {}

  getFaq(): Observable<FaqItem[]> {
    return this.http.get<FaqItem[]>(`${environment.apiUrl}/informations/faq`);
  }
}
