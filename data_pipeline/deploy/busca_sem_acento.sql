-- Deploy edumaps:busca_sem_acento to pg
-- requires: folha_efetivos
--
-- #1129 (rodada HC, HC-02): a configuração de busca em português que ignora
-- os acentos. O dicionário `contrib.unaccent` (extensão já instalada) tira o
-- acento antes do radical: "matriculas" acha "Matrículas", e o ts_headline
-- destaca a palavra do texto original, com o acento.
BEGIN;

CREATE TEXT SEARCH CONFIGURATION public.pt_sem_acento (COPY = pg_catalog.portuguese);
ALTER TEXT SEARCH CONFIGURATION public.pt_sem_acento
  ALTER MAPPING FOR hword, hword_part, word WITH contrib.unaccent, portuguese_stem;

COMMENT ON TEXT SEARCH CONFIGURATION public.pt_sem_acento IS
  'Português sem acento (#1129): unaccent antes do radical. Usada na busca do histórico de conversas do Assistente.';

COMMIT;
