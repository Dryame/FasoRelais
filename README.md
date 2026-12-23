# FasoRelais

Plateforme web de publication et de consultation des projets PFE, PFA et de recherche au Burkina Faso, reliant les étudiants aux besoins réels du terrain (PME, communes, coopératives, associations, centres de santé).

**Conception et développement :** Yameogo Idrissa — 05818959 — yamidrissa@epo.gov.bf  
**Dépôt :** git@github.com:Dryame/FasoRelais.git

---

## 1. Objectifs

- Recenser et vérifier les besoins réels des structures locales.
- Publier les projets académiques (PFE, PFA, Recherche) après validation humaine.
- Classer les travaux par familles, domaines, spécialités et niveaux de complexité.
- Promouvoir la souveraineté numérique : hébergement local possible, mobile-first, respect des données personnelles (CIL Burkina Faso).

---

## 2. Architecture

- **Backend :** Java 17/21, Spring Boot 3.4, Spring Security (JWT + BCrypt), Spring Data JPA, PostgreSQL 18, Flyway (V1 à V8).
- **Frontend :** Angular 17 (standalone, lazy loading), Bootstrap 5, Bootstrap Icons, polices Outfit & Inter.
- **Stockage PDF :** hors répertoire web, validation %PDF-, taille max 10 Mo, nom UUID.
- **Sécurité :** contrôle des rôles côté Spring Boot, consentement d'affichage des coordonnées, journal de validation.

---

## 3. Modules principaux

- **Accueil :** statistiques, accès rapide, projets populaires, domaines clés, besoins terrain.
- **Catalogue :** filtres par famille, domaine, spécialité, complexité et type ; cartes à image d'arrière-plan.
- **Besoins du terrain :** classés par axes de souveraineté numérique (gouvernance locale, réseaux ruraux, santé numérique, langues nationales, cloud souverain, cybersécurité, paiement local).
- **Dépôt :** formulaire guidé en 4 étapes pour les projets (glisser-déposer PDF, compteur 500 caractères) et formulaire dédié pour les besoins terrain.
- **Comptes & Administration :** inscription/connexion (Étudiant, Structure, Encadrant, Admin), file d'attente de validation, refus motivé, journal de validation.
- **À propos & Confidentialité :** mission, guide par profil, FAQ détaillée et politique de confidentialité.

---

## 4. Installation locale (WSL / Linux)

### Prérequis
Java 17+, Maven 3.9+, Node.js 18/20/22, PostgreSQL 14+, Git.

### Base de données
sudo service postgresql start
sudo -u postgres psql -f docs/sql/00_init_db.sql

### Backend
cd backend
mvn spring-boot:run

API : http://localhost:8080 (Flyway applique automatiquement les migrations V1 à V8).

### Frontend
cd frontend
npm install
npm start -- --host 0.0.0.0

Application : http://localhost:4200

---

## 5. Comptes par défaut

- **Administrateur :** admin@fasorelais.bf / Admin123!
- **Concepteur :** yamidrissa@epo.gov.bf / 05818959

---

## 6. Sécurité et conformité

- Mots de passe hachés (BCrypt), aucun secret dans le dépôt.
- Validation humaine obligatoire avant publication.
- Coordonnées affichées uniquement avec consentement explicite.
- Fichiers PDF uniquement, 10 Mo max, stockés dans backend/uploads/pdf/.
- Journalisation des validations dans journal_validation.
