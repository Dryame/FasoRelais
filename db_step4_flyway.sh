#!/usr/bin/env bash
set -euo pipefail

echo "==> Étape 4 : Exécution de Flyway et vérification du schéma"

echo "==> 1) Packaging du backend (sans les tests)..."
(cd backend && mvn -q -DskipTests package)

JAR="backend/target/api-0.0.1-SNAPSHOT.jar"
if [ ! -f "$JAR" ]; then
  echo "ERREUR : JAR introuvable ($JAR)"
  exit 1
fi

echo "==> 2) Lancement ponctuel de Spring Boot pour appliquer Flyway..."
java -jar "$JAR" --spring.main.web-application-type=none

echo ""
echo "==> 3) Vérification des tables dans PostgreSQL :"
PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db -c "\dt"

echo ""
echo "==> 4) Historique Flyway :"
PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db \
  -c "SELECT installed_rank, version, description, success FROM flyway_schema_history ORDER BY installed_rank;"

echo ""
echo "==> 5) Vérification des index créés :"
PGPASSWORD='change_me_local' psql -h localhost -U fasorelais_user -d fasorelais_db \
  -c "SELECT tablename, indexname FROM pg_indexes WHERE schemaname = 'public' ORDER BY tablename, indexname;"

echo ""
echo "==> Étape 4 terminée avec succès."
