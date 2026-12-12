-- Verify edumaps:ideb_indicador_rendimento on pg

DO $$
BEGIN
  PERFORM indicador_rendimento FROM clean.ideb_notas_escolas WHERE false;
  -- carregado: a linha com IDEB observado tem o P (a base vazia passa)
  IF EXISTS (SELECT 1 FROM clean.ideb_notas_escolas WHERE ideb_observado IS NOT NULL)
     AND NOT EXISTS (SELECT 1 FROM clean.ideb_notas_escolas WHERE ideb_observado IS NOT NULL AND indicador_rendimento IS NOT NULL) THEN
    RAISE EXCEPTION 'clean.ideb_notas_escolas.indicador_rendimento não foi carregado';
  END IF;
END $$;
