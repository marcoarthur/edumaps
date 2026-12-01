-- Verify edumaps:pdde_uex_escola on pg

BEGIN;

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['clean.uex_escola_sugestao', 'clean.uex_escola_confirmacao',
                           'clean.uex_escola_auditoria', 'analytics.pdde_escola_mes'] LOOP
    IF to_regclass(t) IS NULL THEN
      RAISE EXCEPTION '% ausente', t;
    END IF;
  END LOOP;
  IF has_table_privilege('edumaps_leitor', 'clean.uex_escola_confirmacao', 'SELECT') THEN
    RAISE EXCEPTION 'clean.uex_escola_confirmacao não pode ser lida pelo edumaps_leitor';
  END IF;
END $$;

ROLLBACK;
