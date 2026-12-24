# FasoRelais

**FasoRelais** est une plateforme web burkinabè qui relie les étudiants aux besoins réels du terrain (PME, communes, coopératives, associations, centres de santé). Elle permet de consulter et publier des projets académiques (PFE, PFA, Recherche) ainsi que des besoins terrain vérifiés, dans une démarche de souveraineté numérique et de protection des données.

---

## Auteur

- **Conception et développement :** Yameogo Idrissa
- **Téléphone :** 05818959
- **E-mail :** yamidrissa@epo.gov.bf
- **Dépôt GitHub :** git@github.com:Dryame/FasoRelais.git

---

## Technologies

- **Frontend :** Angular 17, Bootstrap 5, Bootstrap Icons
- **Backend :** Java 17/21, Spring Boot 3.4, Spring Security (JWT + BLAKE2b (salé et itéré) (avec compatibilité BCrypt pour les anciens hashes)), Spring Data JPA, Flyway
- **Base de données :** PostgreSQL
- **Stockage PDF :** dossier backend/uploads/pdf/ (10 Mo max)

---

## Exécution selon l’appareil

### 1. Sous WSL (Ubuntu) ou Linux — recommandé

Prérequis : Java 17+, Maven 3.9+, Node.js 18/20/22, PostgreSQL 14+, Git.

    # 1) Démarrer PostgreSQL et créer la base
    sudo service postgresql start
    sudo -u postgres psql -f docs/sql/00_init_db.sql

    # 2) Lancer le backend (terminal 1)
    cd backend
    mvn spring-boot:run

    # 3) Lancer le frontend (terminal 2)
    cd frontend
    npm install
    npm start -- --host 0.0.0.0

Ouvrir dans le navigateur : http://localhost:4200

---

### 2. Sous Windows

**Option A (conseillée) : via WSL2 Ubuntu**
- Installer WSL2 + Ubuntu depuis le Microsoft Store.
- Suivre les commandes Linux ci-dessus dans le terminal Ubuntu.
- Ouvrir http://localhost:4200 dans Chrome ou Edge.

**Option B : installation native Windows**
1. Installer Java 17, Maven, Node.js et PostgreSQL.
2. Créer la base avec docs/sql/00_init_db.sql via pgAdmin ou psql.
3. Ouvrir deux terminaux PowerShell dans le dossier du projet :

    cd backend
    mvn spring-boot:run

    cd frontend
    npm install
    npm start

4. Ouvrir http://localhost:4200.

---

### 3. Sous macOS

    brew services start postgresql
    psql postgres -f docs/sql/00_init_db.sql

    # Terminal 1
    cd backend && mvn spring-boot:run

    # Terminal 2
    cd frontend && npm install && npm start -- --host 0.0.0.0

Ouvrir : http://localhost:4200

---

### 4. Depuis un téléphone ou un autre appareil sur le même Wi-Fi

1. Lancer le frontend :

    cd frontend
    npm start -- --host 0.0.0.0

2. Trouver l’adresse IP locale de l’ordinateur :
   - Linux/WSL : hostname -I
   - Windows : ipconfig (Adresse IPv4)

3. Sur l’appareil connecté au même Wi-Fi, ouvrir :

    http://<ADRESSE_IP>:4200

Exemple : http://192.168.1.25:4200

Pour un accès réseau depuis un autre appareil, autoriser l’IP locale dans la configuration CORS du backend (SecurityConfig.java) si nécessaire.

---

## Comptes par défaut

- **Administrateur :** admin@fasorelais.bf / Admin123!
- **Concepteur :** yamidrissa@epo.gov.bf / 05818959

---

## Sécurité et confiance

- Validation obligatoire par l’administration avant toute publication.
- Coordonnées affichées uniquement avec consentement.
- Mots de passe hachés avec BLAKE2b (salé et itéré) (avec compatibilité BCrypt pour les anciens hashes), accès admin par JWT.
- PDF uniquement, 10 Mo maximum.
- Journalisation des validations dans journal_validation.
- Conformité aux principes de la CIL Burkina Faso.
