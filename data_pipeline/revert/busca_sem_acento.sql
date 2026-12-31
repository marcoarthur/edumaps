-- Revert edumaps:busca_sem_acento from pg
BEGIN;
DROP TEXT SEARCH CONFIGURATION IF EXISTS public.pt_sem_acento;
COMMIT;
