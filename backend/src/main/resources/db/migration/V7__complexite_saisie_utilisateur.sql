-- ============================================================
-- FasoRelais - Migration V7
-- Champs de complexité saisis librement par l'utilisateur
-- ============================================================

ALTER TABLE projet ADD COLUMN IF NOT EXISTS ressources_requises VARCHAR(200);
ALTER TABLE projet ADD COLUMN IF NOT EXISTS description_complexite TEXT;
