-- Verify edumaps:rede_pedidos on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.rede_pedidos') IS NULL OR to_regclass('clean.rede_pedidos_escolas') IS NULL THEN
    RAISE EXCEPTION 'tabelas dos pedidos da rede ausentes';
  END IF;
  IF has_table_privilege('edumaps_leitor', 'clean.rede_pedidos', 'SELECT')
     OR has_table_privilege('edumaps_leitor', 'clean.rede_pedidos_escolas', 'SELECT') THEN
    RAISE EXCEPTION 'edumaps_leitor não pode ler os pedidos da rede';
  END IF;
END $$;

ROLLBACK;
