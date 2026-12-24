-- V9 : chiffrement X25519 et signatures Ed25519
ALTER TABLE projet ADD COLUMN IF NOT EXISTS hash_document VARCHAR(128);
ALTER TABLE projet ADD COLUMN IF NOT EXISTS signature_ed25519 VARCHAR(512);
ALTER TABLE structure ADD COLUMN IF NOT EXISTS contact_chiffre TEXT;
