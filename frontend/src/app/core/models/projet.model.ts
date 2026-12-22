export interface Projet {
  id: number;
  titre: string;
  type: 'PFE' | 'PFA' | 'RECHERCHE' | string;
  resume?: string | null;
  annee?: number | null;
  domaine?: string | null;
  specialite?: string | null;
  ville?: string | null;
  taillePdf?: number | null;
  pdfDisponible: boolean;
  pdfUrl?: string | null;
  statut: string;
  auteurNom: string;
  encadrant?: string | null;
  contactEmail?: string | null;
  contactTelephone?: string | null;
  niveauComplexite?: 'STANDARD' | 'INTERMEDIAIRE' | 'AVANCE' | string | null;
  ressourcesRequises?: string | null;
  descriptionComplexite?: string | null;
  imageCouverture?: string | null;
  dateCreation?: string | null;
  datePublication?: string | null;
}
