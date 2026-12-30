-- Verify edumaps:folha_mes_referencia on pg

DO $$
BEGIN
  PERFORM cod6, ano, mes, completo FROM analytics.folha_mes_ref LIMIT 1;
END $$;
