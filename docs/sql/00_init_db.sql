-- FasoRelais : création de la base et de l'utilisateur applicatif (idempotent)
-- À exécuter en tant que superutilisateur PostgreSQL (postgres)

DO
$$
BEGIN
   IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'fasorelais_user') THEN
      CREATE ROLE fasorelais_user WITH LOGIN PASSWORD 'change_me_local';
   END IF;
END
$$;

SELECT 'CREATE DATABASE fasorelais_db OWNER fasorelais_user ENCODING ''UTF8'''
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'fasorelais_db')\gexec

\c fasorelais_db
GRANT ALL ON SCHEMA public TO fasorelais_user;
GRANT ALL PRIVILEGES ON DATABASE fasorelais_db TO fasorelais_user;
