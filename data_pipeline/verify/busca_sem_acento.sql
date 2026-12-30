-- Verify edumaps:busca_sem_acento on pg
DO $$
BEGIN
  IF NOT (to_tsvector('public.pt_sem_acento', 'As Matrículas') @@ plainto_tsquery('public.pt_sem_acento', 'matriculas')) THEN
    RAISE EXCEPTION 'pt_sem_acento não ignora o acento';
  END IF;
END $$;
