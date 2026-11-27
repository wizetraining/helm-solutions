-- Exécuté par PostgreSQL au premier démarrage uniquement (dossier de données vide)
CREATE TABLE IF NOT EXISTS hits (id serial PRIMARY KEY, count integer);
INSERT INTO hits (id, count) VALUES (1, {{ .Values.postgres.initialCount }}) ON CONFLICT (id) DO NOTHING;
