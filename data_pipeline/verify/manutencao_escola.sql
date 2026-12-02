-- Verify edumaps:manutencao_escola on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.manutencao_necessidades') IS NULL THEN
    RAISE EXCEPTION 'clean.manutencao_necessidades ausente';
  END IF;
  PERFORM conservacao FROM clean.inventario_itens WHERE false;
  IF has_table_privilege('edumaps_leitor', 'clean.manutencao_necessidades', 'SELECT') THEN
    RAISE EXCEPTION 'clean.manutencao_necessidades não pode ser lida pelo edumaps_leitor';
  END IF;
END $$;

ROLLBACK;
