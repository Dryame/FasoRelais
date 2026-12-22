#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

export DB_URL="${DB_URL:-jdbc:postgresql://localhost:5432/fasorelais_db}"
export DB_USER="${DB_USER:-fasorelais_user}"
export DB_PASSWORD="${DB_PASSWORD:-change_me_local}"
export JWT_SECRET="${JWT_SECRET:-change_me_local_secret_at_least_32_chars_long}"
export ADMIN_EMAIL="${ADMIN_EMAIL:-yamidrissa@epo.gov.bf}"
export ADMIN_PASSWORD="${ADMIN_PASSWORD:-05818959}"
export PDF_DIR="${PDF_DIR:-$(pwd)/backend/uploads/pdf}"

mkdir -p "$PDF_DIR"
cd backend
mvn -q -DskipTests package
java -jar target/api-0.0.1-SNAPSHOT.jar
