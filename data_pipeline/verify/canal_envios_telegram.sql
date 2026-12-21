-- Verify edumaps:canal_envios_telegram on pg

BEGIN;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_attribute
                  WHERE attrelid = 'clean.canal_envio_destinatarios'::regclass
                    AND attname = 'telegram_chat_id' AND NOT attisdropped) THEN
    RAISE EXCEPTION 'canal_envio_destinatarios.telegram_chat_id ausente';
  END IF;
  IF pg_get_constraintdef((SELECT oid FROM pg_constraint WHERE conname = 'canal_envios_canal_check')) NOT LIKE '%telegram%'
     OR pg_get_constraintdef((SELECT oid FROM pg_constraint WHERE conname = 'canal_optouts_canal_check')) NOT LIKE '%telegram%' THEN
    RAISE EXCEPTION 'o canal telegram não é aceito nos envios ou nas saídas';
  END IF;
END $$;

ROLLBACK;
