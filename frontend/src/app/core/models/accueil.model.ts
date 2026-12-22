import { Projet } from './projet.model';
import { Besoin } from './besoin.model';

export interface AccueilResponse {
  projetsPublies: number;
  besoinsOuverts: number;
  derniersProjets: Projet[];
  besoinsRecents: Besoin[];
}
