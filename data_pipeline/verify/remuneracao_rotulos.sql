-- Verify edumaps:remuneracao_rotulos on pg

DO $$
DECLARE
  n bigint;
BEGIN
  PERFORM 'clean.corrige_rotulos_remuneracao(text)'::regprocedure;
  SELECT count(*) INTO n FROM clean.remuneracao_municipal
   WHERE tipo ~ '(ï¿½|�)' OR mes ~ '^Mar(ï¿½|�)o$';
  IF n > 0 THEN
    RAISE EXCEPTION '% linhas da folha com o tipo ou o mês quebrados (#1026)', n;
  END IF;
END $$;
