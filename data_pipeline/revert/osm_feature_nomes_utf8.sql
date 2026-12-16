-- Revert edumaps:osm_feature_nomes_utf8 from pg
--
-- Conserto de dados (#945): não há o que desfazer. Voltar à dupla
-- codificação seria reintroduzir o defeito; o revert só retira a change do
-- registro.

BEGIN;
COMMIT;
