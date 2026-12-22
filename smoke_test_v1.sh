#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

JAR="backend/target/api-0.0.1-SNAPSHOT.jar"
LOG="backend/target/smoke_v1.log"

echo "==> Build backend..."
(cd backend && mvn -q -DskipTests package)

echo "==> Lancement temporaire du backend..."
java -jar "$JAR" --app.storage.pdf-dir="$(pwd)/backend/uploads/pdf" > "$LOG" 2>&1 &
PID=$!
trap 'kill $PID 2>/dev/null || true; wait $PID 2>/dev/null || true' EXIT

for i in $(seq 1 40); do
  if curl -s http://localhost:8080/api/accueil >/dev/null 2>&1; then
    break
  fi
  sleep 1
done

curl -fsS http://localhost:8080/api/accueil >/dev/null
echo "OK /api/accueil"

CODE_ANON=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/admin/ping)
echo "Admin sans token : HTTP $CODE_ANON"

curl -s -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@fasorelais.bf","password":"Admin123!"}' > /tmp/smoke_login.json

TOKEN=$(sed -n 's/.*"token":"\([^"]*\)".*/\1/p' /tmp/smoke_login.json)
curl -fsS -H "Authorization: Bearer $TOKEN" http://localhost:8080/api/admin/ping
echo ""
echo "TEST DE FUMEE V1 : OK"
