export interface Besoin {
  id: number;
  titre: string;
  probleme: string;
  lieu?: string | null;
  contraintes?: string | null;
  axeSouverainete?: string | null;
  statut: string;
  codeSuivi?: string | null;
  structureNom?: string | null;
  structureType?: string | null;
  structureVille?: string | null;
  structureContact?: string | null;
  consentementAffichageCoordonnees: boolean;
  dateCreation?: string | null;
  dateVerification?: string | null;
}
